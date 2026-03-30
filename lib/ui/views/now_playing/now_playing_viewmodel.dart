import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';

class NowPlayingViewModel extends ReactiveViewModel {
  final _audio = locator<AudioPlayerService>();

  FileItem? get currentTrack => _audio.currentTrack;
  bool get isPlaying => _audio.isPlaying;
  Duration get position => _audio.position;
  Duration get duration => _audio.duration;
  bool get shuffleEnabled => _audio.shuffleEnabled;
  RepeatMode get repeatMode => _audio.repeatMode;
  double get speed => _audio.playbackSpeed;
  List<FileItem> get queue => _audio.queue;
  int get currentIndex => _audio.currentIndex;
  Duration? get remainingSleepTime => _audio.remainingSleepTime;

  bool get isFavorite =>
      currentTrack != null && _audio.isFavorite(currentTrack!.path);

  @override
  List<ListenableServiceMixin> get listenableServices => [_audio];

  Future<void> toggle() => _audio.toggle();
  Future<void> skipNext() => _audio.skipNext();
  Future<void> skipPrevious() => _audio.skipPrevious();
  Future<void> seekTo(Duration position) => _audio.seekTo(position);
  Future<void> toggleShuffle() => _audio.toggleShuffle();
  Future<void> cycleRepeatMode() => _audio.cycleRepeatMode();
  Future<void> setSpeed(double speed) => _audio.setSpeed(speed);

  Future<void> toggleFavorite() async {
    if (currentTrack == null) return;
    await _audio.toggleFavorite(currentTrack!.path);
    notifyListeners();
  }

  void startSleepTimer(Duration duration) => _audio.startSleepTimer(duration);
  void cancelSleepTimer() => _audio.cancelSleepTimer();

  String formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String get trackTitle {
    if (currentTrack == null) return '';
    final name = currentTrack!.name;
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }

  String get trackExtension => currentTrack?.extension.toUpperCase() ?? '';
}
