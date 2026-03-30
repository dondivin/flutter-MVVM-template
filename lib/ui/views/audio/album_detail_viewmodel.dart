import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';
import 'package:fileshare/ui/services/music_library_service.dart';

class AlbumDetailViewModel extends AppBaseViewModel {
  final _audio = locator<AudioPlayerService>();

  late final AlbumInfo album;

  List<FileItem> get tracks => album.tracks;
  int get trackCount => album.trackCount;
  String get albumName => album.name;
  String get formattedDuration => album.formattedDuration;

  String get totalSize {
    final bytes = album.totalSizeBytes;
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  bool get isCurrentAlbumPlaying {
    final current = _audio.currentTrack;
    if (current == null) return false;
    return tracks.any((t) => t.path == current.path) && _audio.isPlaying;
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _audio,
      ];

  void init(AlbumInfo albumInfo) {
    album = albumInfo;
    rebuildUi();
  }

  Future<void> playAll() async {
    if (tracks.isEmpty) return;
    await _audio.setQueue(tracks, startIndex: 0);
  }

  Future<void> shufflePlay() async {
    if (tracks.isEmpty) return;
    await _audio.setQueue(tracks, startIndex: 0);
    if (!_audio.shuffleEnabled) await _audio.toggleShuffle();
  }

  Future<void> playTrack(int index) async {
    if (index < 0 || index >= tracks.length) return;
    await _audio.playFromList(tracks, index);
  }

  String cleanTrackName(String name) {
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }
}
