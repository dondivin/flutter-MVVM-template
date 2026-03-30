import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';
import 'package:fileshare/ui/services/music_library_service.dart';

class ArtistDetailViewModel extends AppBaseViewModel {
  final _audio = locator<AudioPlayerService>();

  late final ArtistInfo artist;

  String get artistName => artist.name;
  int get trackCount => artist.trackCount;
  int get albumCount => artist.albumCount;
  List<AlbumInfo> get albums => artist.albums;
  List<FileItem> get allTracks => artist.allTracks;

  String get totalDuration {
    final totalMs = allTracks.fold<int>(0, (s, t) => s + (t.durationMs ?? 0));
    final d = Duration(milliseconds: totalMs);
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _audio,
      ];

  void init(ArtistInfo artistInfo) {
    artist = artistInfo;
    rebuildUi();
  }

  Future<void> playAll() async {
    if (allTracks.isEmpty) return;
    await _audio.setQueue(allTracks, startIndex: 0);
  }

  Future<void> shufflePlay() async {
    if (allTracks.isEmpty) return;
    await _audio.setQueue(allTracks, startIndex: 0);
    if (!_audio.shuffleEnabled) await _audio.toggleShuffle();
  }

  Future<void> playTrack(int index) async {
    if (index < 0 || index >= allTracks.length) return;
    await _audio.playFromList(allTracks, index);
  }

  Future<void> playAlbum(AlbumInfo album) async {
    if (album.tracks.isEmpty) return;
    await _audio.setQueue(album.tracks, startIndex: 0);
  }

  String cleanTrackName(String name) {
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }
}
