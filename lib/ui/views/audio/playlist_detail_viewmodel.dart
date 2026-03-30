import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/playlist_model.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';
import 'package:fileshare/ui/services/music_library_service.dart';

class PlaylistDetailViewModel extends AppBaseViewModel {
  final _audio = locator<AudioPlayerService>();
  final _library = locator<MusicLibraryService>();

  late Playlist _playlist;
  Playlist get playlist => _playlist;

  List<FileItem> _tracks = [];
  List<FileItem> get tracks => _tracks;

  String get playlistName => _playlist.name;
  int get trackCount => _tracks.length;

  String get totalDuration {
    final totalMs = _tracks.fold<int>(0, (s, t) => s + (t.durationMs ?? 0));
    final d = Duration(milliseconds: totalMs);
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  String get totalSize {
    final bytes = _tracks.fold<int>(0, (s, f) => s + f.sizeBytes);
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _audio,
        _library,
      ];

  void init(Playlist playlist) {
    _playlist = playlist;
    _resolveTracks();
    rebuildUi();
  }

  void _resolveTracks() {
    _tracks = _library.resolvePlaylistTracks(_playlist);
  }

  void _reloadPlaylist() {
    final playlists = _library.getAllPlaylists();
    final updated = playlists.where((p) => p.id == _playlist.id).firstOrNull;
    if (updated != null) {
      _playlist = updated;
      _resolveTracks();
    }
  }

  Future<void> playAll() async {
    if (_tracks.isEmpty) return;
    await _audio.setQueue(_tracks, startIndex: 0);
  }

  Future<void> shufflePlay() async {
    if (_tracks.isEmpty) return;
    await _audio.setQueue(_tracks, startIndex: 0);
    if (!_audio.shuffleEnabled) await _audio.toggleShuffle();
  }

  Future<void> playTrack(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    await _audio.playFromList(_tracks, index);
  }

  Future<void> renamePlaylist(String newName) async {
    if (newName.trim().isEmpty) return;
    _playlist = _playlist.copyWith(name: newName.trim(), updatedAt: DateTime.now());
    await _library.updatePlaylist(_playlist);
    rebuildUi();
  }

  Future<void> removeTrack(int index) async {
    if (index < 0 || index >= _tracks.length) return;
    await _library.removeTrackFromPlaylist(_playlist.id, index);
    _reloadPlaylist();
    rebuildUi();
  }

  Future<void> reorderTrack(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex -= 1;
    await _library.reorderPlaylistTrack(_playlist.id, oldIndex, newIndex);
    _reloadPlaylist();
    rebuildUi();
  }

  Future<void> addTracks(List<FileItem> tracks) async {
    for (final track in tracks) {
      await _library.addTrackToPlaylist(_playlist.id, track.path);
    }
    _reloadPlaylist();
    rebuildUi();
  }

  String cleanTrackName(String name) {
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }

  List<FileItem> get availableTracksToAdd {
    final existing = _playlist.trackPaths.toSet();
    return _library.audioFiles.where((f) => !existing.contains(f.path)).toList();
  }
}
