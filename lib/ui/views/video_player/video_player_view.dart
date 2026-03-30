import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:stacked/stacked.dart';

import 'package:fileshare/ui/services/video_player_service.dart';
import 'package:fileshare/ui/views/video_player/video_player_viewmodel.dart';

class VideoPlayerView extends StackedView<VideoPlayerViewModel> {
  const VideoPlayerView({super.key});

  @override
  Widget builder(
    BuildContext context,
    VideoPlayerViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _VideoPlayerBody(viewModel: viewModel),
    );
  }

  @override
  VideoPlayerViewModel viewModelBuilder(BuildContext context) =>
      VideoPlayerViewModel();

  @override
  void onViewModelReady(VideoPlayerViewModel viewModel) =>
      viewModel.initialise();
}

// ---------------------------------------------------------------------------
// Body (StatefulWidget for gesture / animation state)
// ---------------------------------------------------------------------------

class _VideoPlayerBody extends StatefulWidget {
  final VideoPlayerViewModel viewModel;
  const _VideoPlayerBody({required this.viewModel});

  @override
  State<_VideoPlayerBody> createState() => _VideoPlayerBodyState();
}

enum _DragType { none, horizontal, verticalLeft, verticalRight }

class _VideoPlayerBodyState extends State<_VideoPlayerBody> {
  VideoPlayerViewModel get vm => widget.viewModel;

  // Pointer / drag state
  Offset? _pointerDownPos;
  bool _isDragging = false;
  _DragType _dragType = _DragType.none;
  Timer? _longPressTimer;
  bool _isLongPressing = false;

  // Double-tap detection
  DateTime? _lastTapTime;
  Offset? _lastTapPos;
  Timer? _singleTapTimer;

  // Seek ripple indicator
  int? _seekSide; // -1 left, 1 right
  int _seekAccumulator = 0;
  Timer? _seekIndicatorTimer;

  static const _doubleTapTimeout = Duration(milliseconds: 300);
  static const _longPressDelay = Duration(milliseconds: 500);
  static const _dragSlop = 18.0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    _longPressTimer?.cancel();
    _singleTapTimer?.cancel();
    _seekIndicatorTimer?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Video surface
        _buildVideo(),

        // Gesture capture layer
        Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          child: const SizedBox.expand(),
        ),

        // Seek ripple indicator (double-tap)
        if (_seekSide != null)
          _SeekIndicator(
            side: _seekSide!,
            seconds: _seekAccumulator,
            screenWidth: size.width,
          ),

        // Volume indicator
        if (vm.showVolumeIndicator)
          _VerticalIndicator(
            icon: _volumeIcon(vm.volume),
            value: vm.volume,
            alignment: Alignment.centerRight,
          ),

        // Brightness indicator
        if (vm.showBrightnessIndicator)
          _VerticalIndicator(
            icon: Icons.brightness_6_rounded,
            value: vm.brightness,
            alignment: Alignment.centerLeft,
          ),

        // Long-press 2x badge
        if (vm.isLongPressing)
          Positioned(
            top: MediaQuery.of(context).padding.top + 48,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fast_forward_rounded,
                        color: Colors.white, size: 18),
                    SizedBox(width: 6),
                    Text('2x',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),

        // Horizontal seek preview
        if (vm.isSeeking)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_formatDuration(vm.seekPreviewPosition)} / '
                '${_formatDuration(vm.duration)}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),

        // Buffering spinner
        if (vm.isBuffering && !vm.isSeeking)
          const Center(
            child:
                CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
          ),

        // Controls overlay (auto-hides)
        AnimatedOpacity(
          opacity: vm.controlsVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 250),
          child: IgnorePointer(
            ignoring: !vm.controlsVisible,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Top gradient
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.center,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
                // Bottom gradient
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.center,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
                _buildTopBar(context),
                _buildCenterControls(),
                _buildBottomBar(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Video
  // ---------------------------------------------------------------------------

  Widget _buildVideo() {
    final fit = _mapFit(vm.aspectRatio);
    Widget video = Video(
      controller: vm.videoController,
      fit: fit,
      fill: Colors.black,
      controls: (state) => const SizedBox.shrink(),
      wakelock: false,
    );

    final ratio = _customAspectRatio(vm.aspectRatio);
    if (ratio != null) {
      video = Center(child: AspectRatio(aspectRatio: ratio, child: video));
    }
    return video;
  }

  // ---------------------------------------------------------------------------
  // Top bar
  // ---------------------------------------------------------------------------

  Widget _buildTopBar(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 8,
      right: 8,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 26),
            onPressed: vm.goBack,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              vm.currentFileName,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded,
                color: Colors.white, size: 24),
            onPressed: () => _showSettingsSheet(context),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Center play / pause + skip controls
  // ---------------------------------------------------------------------------

  Widget _buildCenterControls() {
    if (vm.isBuffering) return const SizedBox.shrink();
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _controlIcon(
            Icons.skip_previous_rounded,
            size: 36,
            enabled: vm.hasPrevious,
            onTap: vm.playPrevious,
          ),
          const SizedBox(width: 16),
          _controlIcon(
            Icons.replay_10_rounded,
            size: 34,
            onTap: vm.seekBackward,
          ),
          const SizedBox(width: 20),
          GestureDetector(
            onTap: vm.togglePlay,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                vm.isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          const SizedBox(width: 20),
          _controlIcon(
            Icons.forward_10_rounded,
            size: 34,
            onTap: vm.seekForward,
          ),
          const SizedBox(width: 16),
          _controlIcon(
            Icons.skip_next_rounded,
            size: 36,
            enabled: vm.hasNext,
            onTap: vm.playNext,
          ),
        ],
      ),
    );
  }

  Widget _controlIcon(
    IconData icon, {
    double size = 28,
    bool enabled = true,
    VoidCallback? onTap,
  }) {
    return IconButton(
      iconSize: size,
      icon: Icon(icon, color: enabled ? Colors.white : Colors.white38),
      onPressed: enabled ? onTap : null,
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom bar (slider + time + aspect ratio)
  // ---------------------------------------------------------------------------

  Widget _buildBottomBar(BuildContext context) {
    final posMs = vm.position.inMilliseconds.toDouble();
    final durMs = vm.duration.inMilliseconds.toDouble();
    final maxMs = durMs > 0 ? durMs : 1.0;

    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 8,
      left: 12,
      right: 12,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Seek slider
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape:
                  const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: Colors.red,
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.red,
              overlayColor: Colors.red.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: posMs.clamp(0, maxMs),
              max: maxMs,
              onChanged: (v) =>
                  vm.seekTo(Duration(milliseconds: v.round())),
              onChangeStart: (_) => vm.showControls(),
            ),
          ),

          // Time row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Text(
                  _formatDuration(vm.position),
                  style:
                      const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Text(' / ',
                    style: TextStyle(color: Colors.white38, fontSize: 12)),
                Text(
                  _formatDuration(vm.duration),
                  style:
                      const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Spacer(),
                if (vm.speed != 1.0)
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${vm.speed}x',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.aspect_ratio_rounded,
                      color: Colors.white, size: 22),
                  onPressed: vm.cycleAspectRatio,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Gesture handling (Listener-based to avoid arena conflicts)
  // ---------------------------------------------------------------------------

  void _onPointerDown(PointerDownEvent event) {
    _pointerDownPos = event.localPosition;
    _isDragging = false;
    _dragType = _DragType.none;

    _longPressTimer?.cancel();
    _longPressTimer = Timer(_longPressDelay, () {
      if (!_isDragging) {
        _isLongPressing = true;
        vm.onLongPressStart();
      }
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (_isLongPressing) return;

    if (!_isDragging && _pointerDownPos != null) {
      final delta = event.localPosition - _pointerDownPos!;
      if (delta.distance > _dragSlop) {
        _isDragging = true;
        _longPressTimer?.cancel();

        final screenW = MediaQuery.of(context).size.width;
        if (delta.dx.abs() > delta.dy.abs()) {
          _dragType = _DragType.horizontal;
          vm.onHorizontalSeekStart();
        } else if (_pointerDownPos!.dx < screenW / 2) {
          _dragType = _DragType.verticalLeft;
        } else {
          _dragType = _DragType.verticalRight;
        }
      }
    }

    if (!_isDragging) return;

    final d = event.delta;
    final size = MediaQuery.of(context).size;

    switch (_dragType) {
      case _DragType.horizontal:
        final seekMs =
            (d.dx / size.width * vm.duration.inMilliseconds * 0.5).round();
        vm.onHorizontalSeekUpdate(Duration(milliseconds: seekMs));
        break;
      case _DragType.verticalLeft:
        vm.setBrightness(vm.brightness + (-d.dy / (size.height * 0.5)));
        break;
      case _DragType.verticalRight:
        vm.setVolume(vm.volume + (-d.dy / (size.height * 0.5)));
        break;
      case _DragType.none:
        break;
    }
  }

  void _onPointerUp(PointerUpEvent event) {
    _longPressTimer?.cancel();

    if (_isLongPressing) {
      _isLongPressing = false;
      vm.onLongPressEnd();
      return;
    }

    if (_isDragging) {
      _finishDrag();
      return;
    }

    // Not a drag or long-press — treat as tap / double-tap.
    _handleTap(event.localPosition);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _longPressTimer?.cancel();
    if (_isLongPressing) {
      _isLongPressing = false;
      vm.onLongPressEnd();
    }
    if (_isDragging) _finishDrag();
  }

  void _finishDrag() {
    switch (_dragType) {
      case _DragType.horizontal:
        vm.onHorizontalSeekEnd();
        break;
      case _DragType.verticalLeft:
        vm.hideBrightnessIndicator();
        break;
      case _DragType.verticalRight:
        vm.hideVolumeIndicator();
        break;
      case _DragType.none:
        break;
    }
    _isDragging = false;
    _dragType = _DragType.none;
  }

  // ---------------------------------------------------------------------------
  // Tap / double-tap
  // ---------------------------------------------------------------------------

  void _handleTap(Offset position) {
    final now = DateTime.now();
    final screenW = MediaQuery.of(context).size.width;

    final isDoubleTap = _lastTapTime != null &&
        now.difference(_lastTapTime!) < _doubleTapTimeout &&
        _lastTapPos != null &&
        (position - _lastTapPos!).distance < 50;

    if (isDoubleTap) {
      _singleTapTimer?.cancel();
      _lastTapTime = null;
      _lastTapPos = null;

      if (position.dx < screenW / 2) {
        vm.seekBackward();
        _showSeekRipple(-1);
      } else {
        vm.seekForward();
        _showSeekRipple(1);
      }
    } else {
      _lastTapTime = now;
      _lastTapPos = position;
      _singleTapTimer?.cancel();
      _singleTapTimer = Timer(_doubleTapTimeout, () {
        vm.toggleControls();
        _lastTapTime = null;
        _lastTapPos = null;
      });
    }
  }

  void _showSeekRipple(int side) {
    setState(() {
      if (_seekSide == side) {
        _seekAccumulator += 10;
      } else {
        _seekSide = side;
        _seekAccumulator = 10;
      }
    });

    _seekIndicatorTimer?.cancel();
    _seekIndicatorTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() {
          _seekSide = null;
          _seekAccumulator = 0;
        });
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Settings bottom sheet
  // ---------------------------------------------------------------------------

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _SettingsSheet(viewModel: vm),
    );
  }
}

// =============================================================================
// Seek ripple indicator
// =============================================================================

class _SeekIndicator extends StatelessWidget {
  final int side;
  final int seconds;
  final double screenWidth;

  const _SeekIndicator({
    required this.side,
    required this.seconds,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: side == -1 ? 0 : screenWidth / 2,
      top: 0,
      bottom: 0,
      width: screenWidth / 2,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(40),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                side == -1
                    ? Icons.fast_rewind_rounded
                    : Icons.fast_forward_rounded,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(height: 4),
              Text(
                '${side == -1 ? "\u2212" : "+"}${seconds}s',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Vertical indicator (volume / brightness)
// =============================================================================

class _VerticalIndicator extends StatelessWidget {
  final IconData icon;
  final double value;
  final Alignment alignment;

  const _VerticalIndicator({
    required this.icon,
    required this.value,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 10),
            SizedBox(
              width: 4,
              height: 120,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  FractionallySizedBox(
                    heightFactor: clamped,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${(clamped * 100).round()}%',
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Settings sheet
// =============================================================================

class _SettingsSheet extends StatelessWidget {
  final VideoPlayerViewModel viewModel;
  const _SettingsSheet({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Playback speed
            const Text('Playback Speed',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: VideoPlayerService.supportedSpeeds.map((s) {
                final selected = viewModel.speed == s;
                return ChoiceChip(
                  label: Text('${s}x'),
                  selected: selected,
                  onSelected: (_) {
                    viewModel.setSpeed(s);
                    Navigator.pop(context);
                  },
                  selectedColor: Colors.red,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Colors.grey[800],
                  side: BorderSide.none,
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Audio tracks
            _buildTrackSection(
              context,
              title: 'Audio Track',
              tracks: viewModel
                  .getAudioTracks()
                  .asMap()
                  .entries
                  .map((e) => _TrackOption(
                        label: e.value.title ??
                            e.value.language ??
                            'Track ${e.key + 1}',
                        index: e.key,
                      ))
                  .toList(),
              onSelected: (i) {
                viewModel.setAudioTrack(i);
                Navigator.pop(context);
              },
            ),

            // Subtitle tracks
            _buildTrackSection(
              context,
              title: 'Subtitles',
              tracks: [
                const _TrackOption(label: 'Off', index: -1),
                ...viewModel
                    .getSubtitleTracks()
                    .asMap()
                    .entries
                    .map((e) => _TrackOption(
                          label: e.value.title ??
                              e.value.language ??
                              'Track ${e.key + 1}',
                          index: e.key,
                        )),
              ],
              onSelected: (i) {
                if (i == -1) {
                  viewModel.disableSubtitles();
                } else {
                  viewModel.setSubtitleTrack(i);
                }
                Navigator.pop(context);
              },
            ),

            // Aspect ratio
            const Text('Aspect Ratio',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AspectRatioMode.values.map((mode) {
                final selected = viewModel.aspectRatio == mode;
                return ChoiceChip(
                  label: Text(_aspectRatioLabel(mode)),
                  selected: selected,
                  onSelected: (_) {
                    viewModel.setAspectRatio(mode);
                    Navigator.pop(context);
                  },
                  selectedColor: Colors.red,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Colors.grey[800],
                  side: BorderSide.none,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackSection(
    BuildContext context, {
    required String title,
    required List<_TrackOption> tracks,
    required ValueChanged<int> onSelected,
  }) {
    if (tracks.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        ...tracks.map((t) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title:
                  Text(t.label, style: const TextStyle(color: Colors.white)),
              onTap: () => onSelected(t.index),
            )),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _TrackOption {
  final String label;
  final int index;
  const _TrackOption({required this.label, required this.index});
}

// =============================================================================
// Helpers
// =============================================================================

String _formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60);
  if (h > 0) {
    return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

BoxFit _mapFit(AspectRatioMode mode) {
  switch (mode) {
    case AspectRatioMode.fit:
      return BoxFit.contain;
    case AspectRatioMode.fill:
      return BoxFit.cover;
    case AspectRatioMode.ratio16x9:
    case AspectRatioMode.ratio4x3:
      return BoxFit.contain;
    case AspectRatioMode.original:
      return BoxFit.scaleDown;
  }
}

double? _customAspectRatio(AspectRatioMode mode) {
  switch (mode) {
    case AspectRatioMode.ratio16x9:
      return 16 / 9;
    case AspectRatioMode.ratio4x3:
      return 4 / 3;
    default:
      return null;
  }
}

String _aspectRatioLabel(AspectRatioMode mode) {
  switch (mode) {
    case AspectRatioMode.fit:
      return 'Fit';
    case AspectRatioMode.fill:
      return 'Fill';
    case AspectRatioMode.ratio16x9:
      return '16:9';
    case AspectRatioMode.ratio4x3:
      return '4:3';
    case AspectRatioMode.original:
      return 'Original';
  }
}

IconData _volumeIcon(double vol) {
  if (vol <= 0) return Icons.volume_off_rounded;
  if (vol < 0.3) return Icons.volume_mute_rounded;
  if (vol < 0.7) return Icons.volume_down_rounded;
  return Icons.volume_up_rounded;
}
