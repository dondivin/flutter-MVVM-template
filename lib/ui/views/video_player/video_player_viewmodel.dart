import 'dart:async';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:stacked/stacked.dart';

import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/services/video_player_service.dart';

class VideoPlayerViewModel extends AppBaseViewModel {
  final _playerService = locator<VideoPlayerService>();

  late final VideoController videoController;

  // ── Controls Visibility ──

  bool _controlsVisible = true;
  bool get controlsVisible => _controlsVisible;
  Timer? _hideTimer;

  // ── Indicator Flags ──

  bool _showVolumeIndicator = false;
  bool get showVolumeIndicator => _showVolumeIndicator;

  bool _showBrightnessIndicator = false;
  bool get showBrightnessIndicator => _showBrightnessIndicator;

  bool _isLongPressing = false;
  bool get isLongPressing => _isLongPressing;
  double _speedBeforeLongPress = 1.0;

  // ── Horizontal Seek State ──

  bool _isSeeking = false;
  bool get isSeeking => _isSeeking;

  Duration _seekPreviewPosition = Duration.zero;
  Duration get seekPreviewPosition => _seekPreviewPosition;

  // ── Delegated Service State ──

  bool get isPlaying => _playerService.isPlaying;
  Duration get position => _playerService.position;
  Duration get duration => _playerService.duration;
  Duration get bufferedPosition => _playerService.bufferedPosition;
  bool get isBuffering => _playerService.isBuffering;
  double get speed => _playerService.speed;
  double get volume => _playerService.volume;
  double get brightness => _playerService.brightness;
  String get currentFileName => _playerService.currentFile?.name ?? '';
  bool get hasNext => _playerService.hasNext;
  bool get hasPrevious => _playerService.hasPrevious;
  AspectRatioMode get aspectRatio => _playerService.aspectRatio;
  bool get isCompleted => _playerService.isCompleted;

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _playerService,
      ];

  VideoPlayerViewModel() {
    videoController = VideoController(_playerService.player);
  }

  void initialise() {
    _startHideTimer();
  }

  // ── Controls Visibility ──

  void toggleControls() {
    _controlsVisible = !_controlsVisible;
    if (_controlsVisible) {
      _startHideTimer();
    } else {
      _hideTimer?.cancel();
    }
    rebuildUi();
  }

  void showControls() {
    _controlsVisible = true;
    _startHideTimer();
    rebuildUi();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (isPlaying) {
        _controlsVisible = false;
        rebuildUi();
      }
    });
  }

  // ── Playback Controls ──

  Future<void> togglePlay() async {
    await _playerService.togglePlayPause();
    if (isPlaying) {
      _startHideTimer();
    } else {
      _hideTimer?.cancel();
      _controlsVisible = true;
    }
    rebuildUi();
  }

  Future<void> seekForward() async {
    await _playerService.seekForward();
    showControls();
  }

  Future<void> seekBackward() async {
    await _playerService.seekBackward();
    showControls();
  }

  Future<void> seekTo(Duration target) async {
    await _playerService.seekTo(target);
  }

  Future<void> setSpeed(double rate) async {
    await _playerService.setSpeed(rate);
    rebuildUi();
  }

  // ── Volume / Brightness ──

  Future<void> setVolume(double value) async {
    await _playerService.setVolume(value);
    _showVolumeIndicator = true;
    rebuildUi();
  }

  void hideVolumeIndicator() {
    _showVolumeIndicator = false;
    rebuildUi();
  }

  Future<void> setBrightness(double value) async {
    await _playerService.setBrightness(value);
    _showBrightnessIndicator = true;
    rebuildUi();
  }

  void hideBrightnessIndicator() {
    _showBrightnessIndicator = false;
    rebuildUi();
  }

  // ── Long Press 2x Speed ──

  void onLongPressStart() {
    _speedBeforeLongPress = speed;
    _isLongPressing = true;
    _playerService.setSpeed(2.0);
    rebuildUi();
  }

  void onLongPressEnd() {
    _isLongPressing = false;
    _playerService.setSpeed(_speedBeforeLongPress);
    rebuildUi();
  }

  // ── Horizontal Seek Gesture ──

  void onHorizontalSeekStart() {
    _isSeeking = true;
    _seekPreviewPosition = position;
    rebuildUi();
  }

  void onHorizontalSeekUpdate(Duration delta) {
    _seekPreviewPosition += delta;
    if (_seekPreviewPosition < Duration.zero) {
      _seekPreviewPosition = Duration.zero;
    }
    if (duration > Duration.zero && _seekPreviewPosition > duration) {
      _seekPreviewPosition = duration;
    }
    rebuildUi();
  }

  Future<void> onHorizontalSeekEnd() async {
    _isSeeking = false;
    await seekTo(_seekPreviewPosition);
    rebuildUi();
  }

  // ── Playlist Navigation ──

  Future<void> playNext() async => _playerService.playNext();
  Future<void> playPrevious() async => _playerService.playPrevious();

  // ── Track / Subtitle Management ──

  List<AudioTrack> getAudioTracks() => _playerService.getAudioTracks();
  List<SubtitleTrack> getSubtitleTracks() => _playerService.getSubtitleTracks();
  Future<void> setAudioTrack(int index) => _playerService.setAudioTrack(index);
  Future<void> setSubtitleTrack(int index) =>
      _playerService.setSubtitleTrack(index);
  Future<void> disableSubtitles() => _playerService.disableSubtitles();

  // ── Aspect Ratio ──

  void cycleAspectRatio() {
    const modes = AspectRatioMode.values;
    final next = (modes.indexOf(aspectRatio) + 1) % modes.length;
    _playerService.setAspectRatio(modes[next]);
    rebuildUi();
  }

  void setAspectRatio(AspectRatioMode mode) {
    _playerService.setAspectRatio(mode);
    rebuildUi();
  }

  // ── Navigation ──

  void goBack() => navigationService.back();

  @override
  void dispose() {
    _hideTimer?.cancel();
    _playerService.pause();
    super.dispose();
  }
}
