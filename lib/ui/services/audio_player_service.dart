import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';

enum RepeatMode { off, all, one }

class AudioPlayerService with ListenableServiceMixin {
  static const _tag = 'AudioPlayer';
  static const _maxRecentlyPlayed = 50;
  static const _recentlyPlayedKey = 'recently_played_paths';

  final AudioPlayer _player = AudioPlayer();
  ConcatenatingAudioSource? _playlist;
  final LocalDbService _db = locator<LocalDbService>();

  // ── Reactive State ──

  final ReactiveValue<bool> _isPlaying = ReactiveValue<bool>(false);
  bool get isPlaying => _isPlaying.value;

  final ReactiveValue<FileItem?> _currentTrack = ReactiveValue<FileItem?>(null);
  FileItem? get currentTrack => _currentTrack.value;

  final ReactiveValue<Duration> _position = ReactiveValue<Duration>(Duration.zero);
  Duration get position => _position.value;

  final ReactiveValue<Duration> _duration = ReactiveValue<Duration>(Duration.zero);
  Duration get duration => _duration.value;

  final ReactiveValue<Duration> _bufferedPosition = ReactiveValue<Duration>(Duration.zero);
  Duration get bufferedPosition => _bufferedPosition.value;

  final ReactiveValue<bool> _shuffleEnabled = ReactiveValue<bool>(false);
  bool get shuffleEnabled => _shuffleEnabled.value;

  final ReactiveValue<RepeatMode> _repeatMode = ReactiveValue<RepeatMode>(RepeatMode.off);
  RepeatMode get repeatMode => _repeatMode.value;

  final ReactiveValue<double> _playbackSpeed = ReactiveValue<double>(1.0);
  double get playbackSpeed => _playbackSpeed.value;

  final ReactiveValue<int> _currentIndex = ReactiveValue<int>(0);
  int get currentIndex => _currentIndex.value;

  final ReactiveValue<Duration?> _remainingSleepTime = ReactiveValue<Duration?>(null);
  Duration? get remainingSleepTime => _remainingSleepTime.value;

  List<FileItem> _queue = [];
  List<FileItem> get queue => List.unmodifiable(_queue);

  Timer? _sleepTimer;
  Timer? _sleepCountdown;
  DateTime? _sleepTarget;
  bool _trackCompletionRecorded = false;

  final List<StreamSubscription> _subscriptions = [];

  AudioPlayerService() {
    listenToReactiveValues([
      _isPlaying,
      _currentTrack,
      _position,
      _duration,
      _bufferedPosition,
      _shuffleEnabled,
      _repeatMode,
      _playbackSpeed,
      _currentIndex,
      _remainingSleepTime,
    ]);
    _initStreams();
  }

  // ── Stream Listeners ──

  void _initStreams() {
    _subscriptions.add(
      _player.playerStateStream.listen((state) {
        _isPlaying.value = state.playing;

        if (state.processingState == ProcessingState.completed) {
          _onTrackCompleted();
        }
        notifyListeners();
      }),
    );

    _subscriptions.add(
      _player.positionStream.listen((pos) {
        _position.value = pos;
      }),
    );

    _subscriptions.add(
      _player.durationStream.listen((dur) {
        _duration.value = dur ?? Duration.zero;
      }),
    );

    _subscriptions.add(
      _player.bufferedPositionStream.listen((buf) {
        _bufferedPosition.value = buf;
      }),
    );

    _subscriptions.add(
      _player.currentIndexStream.listen((index) {
        if (index != null && index < _queue.length) {
          _currentIndex.value = index;
          _currentTrack.value = _queue[index];
          _trackCompletionRecorded = false;
          _addToRecentlyPlayed(_queue[index]);
          notifyListeners();
        }
      }),
    );
  }

  void _onTrackCompleted() {
    final track = _currentTrack.value;
    if (track != null && !_trackCompletionRecorded) {
      _trackCompletionRecorded = true;
      _db.recordAudioPlay(track.path);
      LoggerService.debug('Play count incremented: ${track.name}', tag: _tag);
    }
  }

  // ── Playback Controls ──

  Future<void> play() async {
    try {
      await _player.play();
    } catch (e) {
      LoggerService.error('Play failed: $e', tag: _tag);
    }
  }

  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      LoggerService.error('Pause failed: $e', tag: _tag);
    }
  }

  Future<void> toggle() async {
    if (_isPlaying.value) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
      _isPlaying.value = false;
      _position.value = Duration.zero;
      notifyListeners();
    } catch (e) {
      LoggerService.error('Stop failed: $e', tag: _tag);
    }
  }

  Future<void> seekTo(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      LoggerService.error('Seek failed: $e', tag: _tag);
    }
  }

  Future<void> skipNext() async {
    try {
      if (_player.hasNext) {
        await _player.seekToNext();
      } else if (_repeatMode.value == RepeatMode.all && _queue.isNotEmpty) {
        await _player.seek(Duration.zero, index: 0);
      }
    } catch (e) {
      LoggerService.error('Skip next failed: $e', tag: _tag);
    }
  }

  Future<void> skipPrevious() async {
    try {
      if (_position.value.inSeconds > 3) {
        await _player.seek(Duration.zero);
      } else if (_player.hasPrevious) {
        await _player.seekToPrevious();
      } else if (_repeatMode.value == RepeatMode.all && _queue.isNotEmpty) {
        await _player.seek(Duration.zero, index: _queue.length - 1);
      }
    } catch (e) {
      LoggerService.error('Skip previous failed: $e', tag: _tag);
    }
  }

  // ── Queue Management ──

  Future<void> setQueue(List<FileItem> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;

    try {
      _queue = List.from(tracks);
      final sources = tracks.map((t) => AudioSource.file(t.path)).toList();
      _playlist = ConcatenatingAudioSource(children: sources);

      await _player.setAudioSource(_playlist!, initialIndex: startIndex);

      _currentIndex.value = startIndex;
      _currentTrack.value = tracks[startIndex];
      _trackCompletionRecorded = false;

      _addToRecentlyPlayed(tracks[startIndex]);
      notifyListeners();

      LoggerService.info(
        'Queue set: ${tracks.length} tracks, starting at $startIndex',
        tag: _tag,
      );

      await play();
    } catch (e) {
      LoggerService.error('Set queue failed: $e', tag: _tag);
    }
  }

  Future<void> addToQueue(FileItem track) async {
    try {
      _queue.add(track);
      await _playlist?.add(AudioSource.file(track.path));
      notifyListeners();
      LoggerService.debug('Added to queue: ${track.name}', tag: _tag);
    } catch (e) {
      LoggerService.error('Add to queue failed: $e', tag: _tag);
    }
  }

  Future<void> removeFromQueue(int index) async {
    if (index < 0 || index >= _queue.length) return;

    try {
      _queue.removeAt(index);
      await _playlist?.removeAt(index);
      notifyListeners();
    } catch (e) {
      LoggerService.error('Remove from queue failed: $e', tag: _tag);
    }
  }

  Future<void> clearQueue() async {
    try {
      await stop();
      _queue.clear();
      _playlist?.clear();
      _currentTrack.value = null;
      _currentIndex.value = 0;
      notifyListeners();
    } catch (e) {
      LoggerService.error('Clear queue failed: $e', tag: _tag);
    }
  }

  Future<void> moveQueueItem(int from, int to) async {
    if (from < 0 || from >= _queue.length || to < 0 || to >= _queue.length) return;

    try {
      final item = _queue.removeAt(from);
      _queue.insert(to, item);
      await _playlist?.move(from, to);
      notifyListeners();
    } catch (e) {
      LoggerService.error('Move queue item failed: $e', tag: _tag);
    }
  }

  // ── Shuffle ──

  Future<void> toggleShuffle() async {
    try {
      _shuffleEnabled.value = !_shuffleEnabled.value;
      await _player.setShuffleModeEnabled(_shuffleEnabled.value);
      notifyListeners();
      LoggerService.debug('Shuffle: ${_shuffleEnabled.value}', tag: _tag);
    } catch (e) {
      LoggerService.error('Toggle shuffle failed: $e', tag: _tag);
    }
  }

  // ── Repeat ──

  Future<void> cycleRepeatMode() async {
    try {
      switch (_repeatMode.value) {
        case RepeatMode.off:
          _repeatMode.value = RepeatMode.all;
          await _player.setLoopMode(LoopMode.all);
        case RepeatMode.all:
          _repeatMode.value = RepeatMode.one;
          await _player.setLoopMode(LoopMode.one);
        case RepeatMode.one:
          _repeatMode.value = RepeatMode.off;
          await _player.setLoopMode(LoopMode.off);
      }
      notifyListeners();
      LoggerService.debug('Repeat mode: ${_repeatMode.value.name}', tag: _tag);
    } catch (e) {
      LoggerService.error('Cycle repeat mode failed: $e', tag: _tag);
    }
  }

  // ── Speed ──

  Future<void> setSpeed(double speed) async {
    try {
      _playbackSpeed.value = speed;
      await _player.setSpeed(speed);
      notifyListeners();
    } catch (e) {
      LoggerService.error('Set speed failed: $e', tag: _tag);
    }
  }

  // ── Sleep Timer ──

  void startSleepTimer(Duration duration) {
    cancelSleepTimer();

    _sleepTarget = DateTime.now().add(duration);
    _remainingSleepTime.value = duration;

    _sleepTimer = Timer(duration, () {
      pause();
      cancelSleepTimer();
      LoggerService.info('Sleep timer fired — paused playback', tag: _tag);
    });

    _sleepCountdown = Timer.periodic(const Duration(seconds: 1), (_) {
      final remaining = _sleepTarget!.difference(DateTime.now());
      if (remaining.isNegative) {
        _remainingSleepTime.value = null;
        _sleepCountdown?.cancel();
      } else {
        _remainingSleepTime.value = remaining;
      }
      notifyListeners();
    });

    notifyListeners();
    LoggerService.info(
      'Sleep timer started: ${duration.inMinutes} min',
      tag: _tag,
    );
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepCountdown?.cancel();
    _sleepTimer = null;
    _sleepCountdown = null;
    _sleepTarget = null;
    _remainingSleepTime.value = null;
    notifyListeners();
  }

  // ── Favorites ──

  Future<void> toggleFavorite(String filePath) async {
    await _db.toggleFavorite(filePath);
    notifyListeners();
  }

  bool isFavorite(String filePath) => _db.isFavorite(filePath);

  List<FileItem> getFavorites(List<FileItem> allAudioFiles) {
    return allAudioFiles.where((f) => _db.isFavorite(f.path)).toList();
  }

  // ── Play Counts ──

  Map<String, int> get playCounts {
    final box = _db.audioStatsBox;
    final counts = <String, int>{};
    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final stats = Map<String, dynamic>.from(data as Map);
        final count = stats['playCount'] as int? ?? 0;
        if (count > 0) counts[key as String] = count;
      }
    }
    return counts;
  }

  int getPlayCount(String filePath) {
    final data = _db.audioStatsBox.get(filePath);
    if (data == null) return 0;
    return (data as Map)['playCount'] as int? ?? 0;
  }

  // ── Recently Played ──

  List<FileItem> getRecentlyPlayed(List<FileItem> allAudioFiles) {
    final paths = _recentPaths;
    final pathIndex = <String, FileItem>{};
    for (final f in allAudioFiles) {
      pathIndex[f.path] = f;
    }
    return paths.map((p) => pathIndex[p]).whereType<FileItem>().toList();
  }

  List<String> get _recentPaths {
    final raw = _db.preferencesBox.get(_recentlyPlayedKey);
    if (raw == null) return [];
    return List<String>.from(raw as List);
  }

  void _addToRecentlyPlayed(FileItem track) {
    final paths = _recentPaths;
    paths.remove(track.path);
    paths.insert(0, track.path);
    if (paths.length > _maxRecentlyPlayed) {
      paths.removeRange(_maxRecentlyPlayed, paths.length);
    }
    _db.preferencesBox.put(_recentlyPlayedKey, paths);
  }

  // ── Play Single Track (convenience) ──

  Future<void> playSingle(FileItem track) async {
    await setQueue([track]);
  }

  /// Plays a track from a list, queueing the entire list.
  Future<void> playFromList(List<FileItem> tracks, int index) async {
    if (index < 0 || index >= tracks.length) return;
    await setQueue(tracks, startIndex: index);
  }

  // ── Computed ──

  bool get hasQueue => _queue.isNotEmpty;
  bool get hasNext => _currentIndex.value < _queue.length - 1;
  bool get hasPrevious => _currentIndex.value > 0;

  double get progress {
    if (_duration.value.inMilliseconds == 0) return 0;
    return _position.value.inMilliseconds / _duration.value.inMilliseconds;
  }

  // ── Lifecycle ──

  Future<void> dispose() async {
    cancelSleepTimer();
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
    await _player.dispose();
    LoggerService.info('AudioPlayerService disposed', tag: _tag);
  }
}
