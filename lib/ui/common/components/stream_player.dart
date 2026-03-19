import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class StreamPlayer extends StatefulWidget {
  final String url;
  final String title;
  final bool isLive;
  final bool autoPlay;
  final bool showFullscreenButton;
  final VoidCallback? onFullscreenToggle;
  final double? aspectRatio;

  const StreamPlayer({
    super.key,
    required this.url,
    this.title = '',
    this.isLive = false,
    this.autoPlay = true,
    this.showFullscreenButton = true,
    this.onFullscreenToggle,
    this.aspectRatio,
  });

  @override
  State<StreamPlayer> createState() => StreamPlayerState();
}

class StreamPlayerState extends State<StreamPlayer> {
  late final Player _player;
  late final VideoController _controller;

  bool _showControls = true;
  bool _isBuffering = true;
  bool _hasError = false;
  String? _errorMessage;
  Timer? _hideTimer;
  bool _isLandscape = false;

  // Track/subtitle state
  List<AudioTrack> _audioTracks = [];
  AudioTrack? _activeAudioTrack;
  List<SubtitleTrack> _subtitleTracks = [];
  SubtitleTrack? _activeSubtitleTrack;

  Player get player => _player;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _controller = VideoController(_player);

    _player.stream.buffering.listen((buffering) {
      if (mounted) setState(() => _isBuffering = buffering);
    });

    _player.stream.error.listen((error) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = error;
        });
      }
    });

    _player.stream.playing.listen((playing) {
      if (playing && mounted) _startHideTimer();
    });

    _player.stream.tracks.listen((tracks) {
      if (mounted) {
        setState(() {
          _audioTracks = tracks.audio;
          _subtitleTracks = tracks.subtitle;
        });
      }
    });

    _player.stream.track.listen((track) {
      if (mounted) {
        setState(() {
          _activeAudioTrack = track.audio;
          _activeSubtitleTrack = track.subtitle;
        });
      }
    });

    if (widget.autoPlay) {
      _player.open(Media(widget.url));
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    if (_isLandscape) _exitLandscape();
    _player.dispose();
    super.dispose();
  }

  void play(String url) {
    setState(() {
      _hasError = false;
      _errorMessage = null;
    });
    _player.open(Media(url));
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      _startHideTimer();
    } else {
      _hideTimer?.cancel();
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _player.state.playing) {
        setState(() => _showControls = false);
      }
    });
  }

  void _resetHideTimer() {
    if (_showControls) _startHideTimer();
  }

  void _toggleLandscape() {
    if (_isLandscape) {
      _exitLandscape();
    } else {
      _enterLandscape();
    }
    _resetHideTimer();
  }

  void _enterLandscape() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    setState(() => _isLandscape = true);
  }

  void _exitLandscape() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    setState(() => _isLandscape = false);
  }

  void _showAudioTrackPicker() {
    if (_audioTracks.length <= 1) return;
    _resetHideTimer();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _TrackPickerSheet(
        title: 'Audio',
        tracks: _audioTracks
            .map((t) => _TrackOption(
                  id: t.id,
                  label: t.title ?? t.language ?? t.id,
                  active: t.id == _activeAudioTrack?.id,
                ))
            .toList(),
        onSelected: (id) {
          final track = _audioTracks.firstWhere((t) => t.id == id);
          _player.setAudioTrack(track);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showSubtitlePicker() {
    _resetHideTimer();
    final options = <_TrackOption>[
      _TrackOption(
        id: 'no',
        label: 'Off',
        active:
            _activeSubtitleTrack == null || _activeSubtitleTrack == SubtitleTrack.no(),
      ),
      ..._subtitleTracks
          .where((t) => t != SubtitleTrack.no())
          .map((t) => _TrackOption(
                id: t.id,
                label: t.title ?? t.language ?? t.id,
                active: t.id == _activeSubtitleTrack?.id,
              )),
    ];

    if (options.length <= 1) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _TrackPickerSheet(
        title: 'Subtitles',
        tracks: options,
        onSelected: (id) {
          if (id == 'no') {
            _player.setSubtitleTrack(SubtitleTrack.no());
          } else {
            final track = _subtitleTracks.firstWhere((t) => t.id == id);
            _player.setSubtitleTrack(track);
          }
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleControls,
      onDoubleTapDown: (details) {
        if (widget.isLive) return;
        final width = MediaQuery.of(context).size.width;
        final tapX = details.globalPosition.dx;
        if (tapX < width / 2) {
          _player.seek(
              _player.state.position - const Duration(seconds: 10));
        } else {
          _player.seek(
              _player.state.position + const Duration(seconds: 10));
        }
        _resetHideTimer();
      },
      child: Container(
        color: Colors.black,
        child: AspectRatio(
          aspectRatio: widget.aspectRatio ?? 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Video(
                controller: _controller,
                controls: NoVideoControls,
                fill: Colors.black,
                subtitleViewConfiguration: const SubtitleViewConfiguration(
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    backgroundColor: Color(0x88000000),
                  ),
                  padding: EdgeInsets.only(bottom: 40),
                ),
              ),

              if (_isBuffering && !_hasError)
                const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                ),

              if (_hasError) _buildErrorOverlay(),

              AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: IgnorePointer(
                  ignoring: !_showControls,
                  child: _buildControlsOverlay(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Unable to play this stream',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => play(widget.url),
              icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
              label: const Text('Retry',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsOverlay() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black54, Colors.transparent, Colors.black54],
          stops: [0.0, 0.4, 1.0],
        ),
      ),
      child: Column(
        children: [
          _buildTopBar(),
          const Spacer(),
          _buildCenterControls(),
          const Spacer(),
          if (!widget.isLive) _buildSeekBar(),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    if (widget.title.isEmpty) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.isLive)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'LIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCenterControls() {
    return StreamBuilder<bool>(
      stream: _player.stream.playing,
      builder: (context, snapshot) {
        final playing = snapshot.data ?? false;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!widget.isLive)
              _ControlIcon(
                icon: Icons.replay_10,
                size: 30,
                onTap: () {
                  _player.seek(_player.state.position -
                      const Duration(seconds: 10));
                  _resetHideTimer();
                },
              ),
            const SizedBox(width: 20),
            GestureDetector(
              onTap: () {
                _player.playOrPause();
                _resetHideTimer();
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  playing ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(width: 20),
            if (!widget.isLive)
              _ControlIcon(
                icon: Icons.forward_10,
                size: 30,
                onTap: () {
                  _player.seek(_player.state.position +
                      const Duration(seconds: 10));
                  _resetHideTimer();
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildSeekBar() {
    return StreamBuilder<Duration>(
      stream: _player.stream.position,
      builder: (context, posSnapshot) {
        return StreamBuilder<Duration>(
          stream: _player.stream.duration,
          builder: (context, durSnapshot) {
            final position = posSnapshot.data ?? Duration.zero;
            final duration = durSnapshot.data ?? Duration.zero;
            final progress = duration.inMilliseconds > 0
                ? position.inMilliseconds / duration.inMilliseconds
                : 0.0;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Text(
                    _formatDuration(position),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: const SliderThemeData(
                        trackHeight: 3,
                        thumbShape: RoundSliderThumbShape(
                            enabledThumbRadius: 5),
                        overlayShape: RoundSliderOverlayShape(
                            overlayRadius: 10),
                        activeTrackColor: Colors.white,
                        inactiveTrackColor: Colors.white24,
                        thumbColor: Colors.white,
                        overlayColor: Colors.white24,
                      ),
                      child: Slider(
                        value: progress.clamp(0.0, 1.0),
                        onChanged: (value) {
                          _player.seek(Duration(
                            milliseconds:
                                (value * duration.inMilliseconds).round(),
                          ));
                          _resetHideTimer();
                        },
                      ),
                    ),
                  ),
                  Text(
                    _formatDuration(duration),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          // Speed selector
          StreamBuilder<double>(
            stream: _player.stream.rate,
            builder: (context, snapshot) {
              final rate = snapshot.data ?? 1.0;
              return GestureDetector(
                onTap: () {
                  final rates = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
                  final idx = rates.indexOf(rate);
                  final next = rates[(idx + 1) % rates.length];
                  _player.setRate(next);
                  _resetHideTimer();
                },
                child: _ControlChip(label: '${rate}x'),
              );
            },
          ),
          const SizedBox(width: 8),

          // Volume control
          StreamBuilder<double>(
            stream: _player.stream.volume,
            builder: (context, snapshot) {
              final volume = snapshot.data ?? 100.0;
              return GestureDetector(
                onTap: () {
                  _player.setVolume(volume > 0 ? 0.0 : 100.0);
                  _resetHideTimer();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      volume <= 0
                          ? Icons.volume_off
                          : volume < 50
                              ? Icons.volume_down
                              : Icons.volume_up,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(
                      width: 60,
                      child: SliderTheme(
                        data: const SliderThemeData(
                          trackHeight: 2,
                          thumbShape: RoundSliderThumbShape(
                              enabledThumbRadius: 4),
                          overlayShape: RoundSliderOverlayShape(
                              overlayRadius: 8),
                          activeTrackColor: Colors.white,
                          inactiveTrackColor: Colors.white24,
                          thumbColor: Colors.white,
                          overlayColor: Colors.white24,
                        ),
                        child: Slider(
                          value: (volume / 100).clamp(0.0, 1.0),
                          onChanged: (v) {
                            _player.setVolume(v * 100);
                            _resetHideTimer();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const Spacer(),

          // Subtitles button
          if (_subtitleTracks.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _ControlIcon(
                icon: Icons.subtitles,
                size: 22,
                onTap: _showSubtitlePicker,
              ),
            ),

          // Audio tracks button
          if (_audioTracks.length > 1)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _ControlIcon(
                icon: Icons.audiotrack,
                size: 22,
                onTap: _showAudioTrackPicker,
              ),
            ),

          // Landscape toggle
          _ControlIcon(
            icon: _isLandscape
                ? Icons.fullscreen_exit
                : Icons.screen_rotation,
            size: 22,
            onTap: _toggleLandscape,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

// =============================================================================
// Helper widgets
// =============================================================================

class _ControlIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _ControlIcon({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: Colors.white, size: size),
    );
  }
}

class _ControlChip extends StatelessWidget {
  final String label;
  const _ControlChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}

class _TrackOption {
  final String id;
  final String label;
  final bool active;
  const _TrackOption({
    required this.id,
    required this.label,
    this.active = false,
  });
}

class _TrackPickerSheet extends StatelessWidget {
  final String title;
  final List<_TrackOption> tracks;
  final ValueChanged<String> onSelected;

  const _TrackPickerSheet({
    required this.title,
    required this.tracks,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...tracks.map((t) => ListTile(
                leading: Icon(
                  t.active ? Icons.check_circle : Icons.circle_outlined,
                  color: t.active ? Colors.blue : Colors.white54,
                  size: 20,
                ),
                title: Text(
                  t.label,
                  style: TextStyle(
                    color: t.active ? Colors.blue : Colors.white,
                    fontWeight:
                        t.active ? FontWeight.w700 : FontWeight.normal,
                  ),
                ),
                onTap: () => onSelected(t.id),
              )),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
