import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';

class QueueViewModel extends ReactiveViewModel {
  final _audio = locator<AudioPlayerService>();

  List<FileItem> get queue => _audio.queue;
  int get currentIndex => _audio.currentIndex;
  FileItem? get currentTrack => _audio.currentTrack;

  @override
  List<ListenableServiceMixin> get listenableServices => [_audio];

  Future<void> removeFromQueue(int index) => _audio.removeFromQueue(index);
  Future<void> clearQueue() => _audio.clearQueue();

  Future<void> moveQueueItem(int oldIndex, int newIndex) async {
    int to = newIndex;
    if (oldIndex < to) to -= 1;
    await _audio.moveQueueItem(oldIndex, to);
  }

  Future<void> playFromQueue(int index) async {
    await _audio.setQueue(queue, startIndex: index);
  }

  String cleanName(String name) {
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }

  String formatDuration(int? durationMs) {
    if (durationMs == null) return '';
    final d = Duration(milliseconds: durationMs);
    final m = d.inMinutes;
    final s = d.inSeconds.remainder(60);
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
