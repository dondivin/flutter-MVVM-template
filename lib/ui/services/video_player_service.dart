import 'dart:async';

import 'package:media_kit/media_kit.dart';
import 'package:stacked/stacked.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:volume_controller/volume_controller.dart';

import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';

enum AspectRatioMode { fit, fill, ratio16x9, ratio4x3, original }

class VideoPlayerService with ListenableServiceMixin {
  static const _tag = 'VideoPlayer';

  static const supportedSpeeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  static const _seekStepMs = 10000;

  // Persist every 5 seconds while playing
  static const _positionSaveInterval = Duration(seconds: 5);

  // Don't restore if less than 5s into the file
  static const _minRestorePositionMs = 5000;

  // Clear saved position when within 10s of the end
  static const _endThresholdMs = 10000;

  final LocalDbService _localDb = locator<LocalDbService>();

  late final Player _player;
  Player get player => _player;

  // ── Reactive State ──

  final ReactiveValue<bool> _isPlaying = ReactiveValue<bool>(false);
  bool get isPlaying => _isPlaying.value;

  final ReactiveValue<Duration> _position = ReactiveValue<Duration>(Duration.zero);
  Duration get position => _position.value;

  final ReactiveValue<Duration> _duration = ReactiveValue<Duration>(Duration.zero);
  Duration get duration => _duration.value;

  final ReactiveValue<Duration> _bufferedPosition = ReactiveValue<Duration>(Duration.zero);
  Duration get bufferedPosition => _bufferedPosition.value;

  final ReactiveValue<bool> _isBuffering = ReactiveValue<bool>(false);
  bool get isBuffering => _isBuffering.value;

  final ReactiveValue<double> _volume = ReactiveValue<double>(1.0);
  double get volume => _volume.value;

  final ReactiveValue<double> _speed = ReactiveValue<double>(1.0);
  double get speed => _speed.value;

  final ReactiveValue<double> _brightness = ReactiveValue<double>(1.0);
  double get brightness => _brightness.value;

  final ReactiveValue<FileItem?> _currentFile = ReactiveValue<FileItem?>(null);
  FileItem? get currentFile => _currentFile.value;

  final ReactiveValue<AspectRatioMode> _aspectRatio =
      ReactiveValue<AspectRatioMode>(AspectRatioMode.fit);
  AspectRatioMode get aspectRatio => _aspectRatio.value;

  final ReactiveValue<bool> _isCompleted = ReactiveValue<bool>(false);
  bool get isCompleted => _isCompleted.value;

  // ── Playlist State ──

  List<FileItem> _playlist = [];
  List<FileItem> get playlist => List.unmodifiable(_playlist);

  int _currentIndex = -1;
  int get currentIndex => _currentIndex;
  bool get hasNext => _currentIndex < _playlist.length - 1;
  bool get hasPrevious => _currentIndex > 0;

  // ── Internals ──

  final List<StreamSubscription> _subscriptions = [];
  Timer? _positionSaveTimer;

  VideoPlayerService() {
    _player = Player();
    _bindStreams();
    _initBrightness();
    _initVolume();

    listenToReactiveValues([
      _isPlaying,
      _position,
      _duration,
      _bufferedPosition,
      _isBuffering,
      _volume,
      _speed,
      _brightness,
      _currentFile,
      _aspectRatio,
      _isCompleted,
    ]);
  }

  // ── Stream Bindings ──

  void _bindStreams() {
    _subscriptions.addAll([
      _player.stream.playing.listen((playing) {
        _isPlaying.value = playing;
        _handleWakelock(playing);
        if (playing) {
          _startPositionSaveTimer();
        } else {
          _stopPositionSaveTimer();
          _saveCurrentPosition();
        }
        notifyListeners();
      }),
      _player.stream.position.listen((pos) {
        _position.value = pos;
        _checkCompletion();
        notifyListeners();
      }),
      _player.stream.duration.listen((dur) {
        _duration.value = dur;
        notifyListeners();
      }),
      _player.stream.buffer.listen((buf) {
        _bufferedPosition.value = buf;
        notifyListeners();
      }),
      _player.stream.buffering.listen((buffering) {
        _isBuffering.value = buffering;
        notifyListeners();
      }),
      _player.stream.volume.listen((vol) {
        _volume.value = vol / 100.0;
        notifyListeners();
      }),
      _player.stream.rate.listen((rate) {
        _speed.value = rate;
        notifyListeners();
      }),
      _player.stream.completed.listen((completed) {
        if (completed) {
          _isCompleted.value = true;
          _clearCurrentPosition();
          if (hasNext) {
            playNext();
          }
          notifyListeners();
        }
      }),
    ]);
  }

  Future<void> _initBrightness() async {
    try {
      final current = await ScreenBrightness().current;
      _brightness.value = current;
    } catch (e) {
      LoggerService.warning('Could not read brightness: $e', tag: _tag);
    }
  }

  Future<void> _initVolume() async {
    try {
      VolumeController().showSystemUI = false;
      final current = await VolumeController().getVolume();
      _volume.value = current;
    } catch (e) {
      LoggerService.warning('Could not read volume: $e', tag: _tag);
    }
  }

  // ── File / Playlist Opening ──

  Future<void> openFile(FileItem file) async {
    await openPlaylist([file], 0);
  }

  Future<void> openPlaylist(List<FileItem> files, int startIndex) async {
    if (files.isEmpty) return;
    final index = startIndex.clamp(0, files.length - 1);

    _playlist = List.from(files);
    _currentIndex = index;

    await _openAtIndex(index);
  }

  Future<void> _openAtIndex(int index) async {
    if (index < 0 || index >= _playlist.length) return;

    _currentIndex = index;
    final file = _playlist[index];

    _currentFile.value = file;
    _isCompleted.value = false;
    _position.value = Duration.zero;
    _duration.value = Duration.zero;
    notifyListeners();

    try {
      await _player.open(Media(file.path));

      final savedMs = _localDb.getVideoPosition(file.path);
      if (savedMs != null && savedMs > _minRestorePositionMs) {
        await _player.seek(Duration(milliseconds: savedMs));
        LoggerService.debug(
          'Restored position ${savedMs}ms for ${file.name}',
          tag: _tag,
        );
      }

      await _player.setRate(_speed.value);

      LoggerService.info('Opened: ${file.name}', tag: _tag);
    } catch (e) {
      LoggerService.error('Failed to open ${file.name}: $e', tag: _tag);
    }
  }

  // ── Playback Controls ──

  Future<void> play() async => _player.play();

  Future<void> pause() async => _player.pause();

  Future<void> togglePlayPause() async {
    await _player.playOrPause();
  }

  Future<void> stop() async {
    _saveCurrentPosition();
    await _player.stop();
    _currentFile.value = null;
    _playlist = [];
    _currentIndex = -1;
    _isCompleted.value = false;
    _handleWakelock(false);
    notifyListeners();
  }

  Future<void> seekTo(Duration position) async {
    await _player.seek(position);
  }

  Future<void> seekForward() async {
    final target = _position.value + const Duration(milliseconds: _seekStepMs);
    final clamped = target > _duration.value ? _duration.value : target;
    await _player.seek(clamped);
  }

  Future<void> seekBackward() async {
    final target = _position.value - const Duration(milliseconds: _seekStepMs);
    final clamped = target < Duration.zero ? Duration.zero : target;
    await _player.seek(clamped);
  }

  // ── Playlist Navigation ──

  Future<void> playNext() async {
    if (!hasNext) return;
    _saveCurrentPosition();
    await _openAtIndex(_currentIndex + 1);
  }

  Future<void> playPrevious() async {
    if (!hasPrevious) return;
    _saveCurrentPosition();
    await _openAtIndex(_currentIndex - 1);
  }

  // ── Speed ──

  Future<void> setSpeed(double rate) async {
    if (!supportedSpeeds.contains(rate)) return;
    _speed.value = rate;
    await _player.setRate(rate);
    notifyListeners();
  }

  // ── Audio Tracks ──

  List<AudioTrack> getAudioTracks() {
    return _player.state.tracks.audio;
  }

  Future<void> setAudioTrack(int index) async {
    final tracks = _player.state.tracks.audio;
    if (index >= 0 && index < tracks.length) {
      await _player.setAudioTrack(tracks[index]);
      LoggerService.debug('Audio track set to index $index', tag: _tag);
    }
  }

  // ── Subtitle Tracks ──

  List<SubtitleTrack> getSubtitleTracks() {
    return _player.state.tracks.subtitle;
  }

  Future<void> setSubtitleTrack(int index) async {
    final tracks = _player.state.tracks.subtitle;
    if (index >= 0 && index < tracks.length) {
      await _player.setSubtitleTrack(tracks[index]);
      LoggerService.debug('Subtitle track set to index $index', tag: _tag);
    }
  }

  Future<void> disableSubtitles() async {
    await _player.setSubtitleTrack(SubtitleTrack.no());
  }

  // ── Aspect Ratio ──

  void setAspectRatio(AspectRatioMode mode) {
    _aspectRatio.value = mode;
    notifyListeners();
  }

  // ── Brightness ──

  Future<void> setBrightness(double value) async {
    final clamped = value.clamp(0.0, 1.0);
    try {
      await ScreenBrightness().setScreenBrightness(clamped);
      _brightness.value = clamped;
      notifyListeners();
    } catch (e) {
      LoggerService.warning('Could not set brightness: $e', tag: _tag);
    }
  }

  Future<void> resetBrightness() async {
    try {
      await ScreenBrightness().resetScreenBrightness();
      _brightness.value = await ScreenBrightness().current;
      notifyListeners();
    } catch (e) {
      LoggerService.warning('Could not reset brightness: $e', tag: _tag);
    }
  }

  // ── Volume ──

  Future<void> setVolume(double value) async {
    final clamped = value.clamp(0.0, 1.0);
    try {
      VolumeController().setVolume(clamped, showSystemUI: false);
      _volume.value = clamped;
      await _player.setVolume(clamped * 100);
      notifyListeners();
    } catch (e) {
      LoggerService.warning('Could not set volume: $e', tag: _tag);
    }
  }

  // ── Wakelock ──

  Future<void> _handleWakelock(bool enable) async {
    try {
      if (enable) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (e) {
      LoggerService.warning('Wakelock error: $e', tag: _tag);
    }
  }

  // ── Position Persistence ──

  void _startPositionSaveTimer() {
    _stopPositionSaveTimer();
    _positionSaveTimer = Timer.periodic(_positionSaveInterval, (_) {
      _saveCurrentPosition();
    });
  }

  void _stopPositionSaveTimer() {
    _positionSaveTimer?.cancel();
    _positionSaveTimer = null;
  }

  void _saveCurrentPosition() {
    final file = _currentFile.value;
    if (file == null) return;

    final ms = _position.value.inMilliseconds;
    if (ms < _minRestorePositionMs) return;

    _localDb.saveVideoPosition(file.path, ms);
  }

  void _clearCurrentPosition() {
    final file = _currentFile.value;
    if (file == null) return;
    _localDb.clearVideoPosition(file.path);
  }

  void _checkCompletion() {
    if (_duration.value.inMilliseconds <= 0) return;
    final remaining =
        _duration.value.inMilliseconds - _position.value.inMilliseconds;
    if (remaining < _endThresholdMs && remaining >= 0) {
      _clearCurrentPosition();
    }
  }

  // ── Dispose ──

  Future<void> dispose() async {
    _stopPositionSaveTimer();
    _saveCurrentPosition();

    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();

    await _handleWakelock(false);

    try {
      await ScreenBrightness().resetScreenBrightness();
    } catch (_) {}

    await _player.dispose();

    _currentFile.value = null;
    _playlist = [];
    _currentIndex = -1;

    LoggerService.info('VideoPlayerService disposed', tag: _tag);
  }
}
