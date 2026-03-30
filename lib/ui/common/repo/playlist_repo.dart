import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/playlist_model.dart';
import 'package:fileshare/ui/services/local_db_service.dart';

class PlaylistRepo {
  final LocalDbService _db = locator<LocalDbService>();

  Future<Playlist> create(String name) async {
    final now = DateTime.now();
    final playlist = Playlist(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      trackPaths: const [],
      createdAt: now,
      updatedAt: now,
    );
    await _db.savePlaylist(playlist.id, playlist.toMap());
    return playlist;
  }

  List<Playlist> getAll() {
    return _db.getAllPlaylists().map(Playlist.fromMap).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Playlist? getById(String id) {
    final data = _db.getPlaylist(id);
    return data != null ? Playlist.fromMap(data) : null;
  }

  Future<void> update(Playlist playlist) async {
    await _db.savePlaylist(
      playlist.id,
      playlist.copyWith(updatedAt: DateTime.now()).toMap(),
    );
  }

  Future<void> delete(String id) async {
    await _db.deletePlaylist(id);
  }

  Future<Playlist?> addTrack(String playlistId, String filePath) async {
    final playlist = getById(playlistId);
    if (playlist == null) return null;
    if (playlist.trackPaths.contains(filePath)) return playlist;

    final updated = playlist.copyWith(
      trackPaths: [...playlist.trackPaths, filePath],
    );
    await update(updated);
    return updated;
  }

  Future<Playlist?> removeTrack(String playlistId, String filePath) async {
    final playlist = getById(playlistId);
    if (playlist == null) return null;

    final updated = playlist.copyWith(
      trackPaths: playlist.trackPaths.where((p) => p != filePath).toList(),
    );
    await update(updated);
    return updated;
  }

  Future<Playlist?> reorderTracks(
      String playlistId, int from, int to) async {
    final playlist = getById(playlistId);
    if (playlist == null) return null;

    final paths = List<String>.from(playlist.trackPaths);
    if (from < 0 || from >= paths.length || to < 0 || to >= paths.length) {
      return playlist;
    }

    final item = paths.removeAt(from);
    paths.insert(to, item);

    final updated = playlist.copyWith(trackPaths: paths);
    await update(updated);
    return updated;
  }
}
