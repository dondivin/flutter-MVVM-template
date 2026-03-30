import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/playlist_model.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';

class AlbumInfo {
  final String name;
  final String folderPath;
  final List<FileItem> tracks;
  final int totalSizeBytes;

  AlbumInfo({
    required this.name,
    required this.folderPath,
    required this.tracks,
    required this.totalSizeBytes,
  });

  int get trackCount => tracks.length;

  int get totalDurationMs =>
      tracks.fold<int>(0, (sum, t) => sum + (t.durationMs ?? 0));

  String get formattedDuration {
    final d = Duration(milliseconds: totalDurationMs);
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}

class ArtistInfo {
  final String name;
  final List<AlbumInfo> albums;
  final List<FileItem> allTracks;

  ArtistInfo({
    required this.name,
    required this.albums,
    required this.allTracks,
  });

  int get trackCount => allTracks.length;
  int get albumCount => albums.length;
}

class MusicLibraryService with ListenableServiceMixin {
  static const _tag = 'MusicLibrary';

  final FileScannerService _scanner = locator<FileScannerService>();
  final LocalDbService _db = locator<LocalDbService>();

  MusicLibraryService() {
    listenToReactiveValues([]);
  }

  List<FileItem> get audioFiles => _scanner.getFilesByCategory(FileCategory.audio);

  // ── Albums (grouped by parent folder) ──

  List<AlbumInfo> getAlbums() {
    final grouped = <String, List<FileItem>>{};
    for (final file in audioFiles) {
      final parts = file.path.split('/');
      final folder = parts.length > 1 ? parts[parts.length - 2] : 'Unknown';
      grouped.putIfAbsent(folder, () => []).add(file);
    }

    final albums = grouped.entries.map((e) {
      final totalSize = e.value.fold<int>(0, (s, f) => s + f.sizeBytes);
      return AlbumInfo(
        name: e.key,
        folderPath: _parentPath(e.value.first.path),
        tracks: e.value..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        totalSizeBytes: totalSize,
      );
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return albums;
  }

  // ── Artists (grouped by grandparent folder or "Unknown") ──

  List<ArtistInfo> getArtists() {
    final albumsByArtist = <String, List<AlbumInfo>>{};
    final tracksByArtist = <String, List<FileItem>>{};

    for (final album in getAlbums()) {
      final parts = album.folderPath.split('/');
      final artist = parts.length > 1 ? parts[parts.length - 2] : 'Unknown';
      albumsByArtist.putIfAbsent(artist, () => []).add(album);
      tracksByArtist.putIfAbsent(artist, () => []).addAll(album.tracks);
    }

    return albumsByArtist.entries.map((e) {
      return ArtistInfo(
        name: e.key,
        albums: e.value,
        allTracks: tracksByArtist[e.key] ?? [],
      );
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  // ── Genres (grouped by file extension) ──

  Map<String, List<FileItem>> getGenres() {
    final grouped = <String, List<FileItem>>{};
    for (final file in audioFiles) {
      final genre = file.extension.toUpperCase();
      grouped.putIfAbsent(genre, () => []).add(file);
    }
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  // ── Folders (grouped by directory path) ──

  Map<String, List<FileItem>> getFolders() {
    final grouped = <String, List<FileItem>>{};
    for (final file in audioFiles) {
      final folder = _parentPath(file.path);
      grouped.putIfAbsent(folder, () => []).add(file);
    }
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  // ── Alpha-scroll groups ──

  Map<String, List<FileItem>> getAlphaGroups() {
    final grouped = <String, List<FileItem>>{};
    for (final file in audioFiles) {
      final first = file.name.isNotEmpty ? file.name[0].toUpperCase() : '#';
      final key = RegExp(r'[A-Z]').hasMatch(first) ? first : '#';
      grouped.putIfAbsent(key, () => []).add(file);
    }
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  // ── Playlist CRUD ──

  List<Playlist> getAllPlaylists() {
    return _db.getAllPlaylists().map((m) {
      final trackPaths = m['trackPaths'];
      if (trackPaths is List) {
        m['trackPaths'] = trackPaths.map((e) => e.toString()).toList();
      }
      return Playlist.fromMap(m);
    }).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<Playlist> createPlaylist(String name) async {
    final now = DateTime.now();
    final playlist = Playlist(
      id: 'pl_${now.millisecondsSinceEpoch}',
      name: name,
      createdAt: now,
      updatedAt: now,
    );
    await _db.savePlaylist(playlist.id, playlist.toMap());
    notifyListeners();
    LoggerService.info('Created playlist: $name', tag: _tag);
    return playlist;
  }

  Future<void> updatePlaylist(Playlist playlist) async {
    final updated = playlist.copyWith(updatedAt: DateTime.now());
    await _db.savePlaylist(updated.id, updated.toMap());
    notifyListeners();
  }

  Future<void> deletePlaylist(String id) async {
    await _db.deletePlaylist(id);
    notifyListeners();
    LoggerService.info('Deleted playlist: $id', tag: _tag);
  }

  Future<void> addTrackToPlaylist(String playlistId, String trackPath) async {
    final data = _db.getPlaylist(playlistId);
    if (data == null) return;

    final raw = data['trackPaths'];
    final paths = (raw is List) ? raw.map((e) => e.toString()).toList() : <String>[];
    if (paths.contains(trackPath)) return;

    paths.add(trackPath);
    data['trackPaths'] = paths;
    data['updatedAt'] = DateTime.now().toIso8601String();
    await _db.savePlaylist(playlistId, data);
    notifyListeners();
  }

  Future<void> removeTrackFromPlaylist(String playlistId, int index) async {
    final data = _db.getPlaylist(playlistId);
    if (data == null) return;

    final raw = data['trackPaths'];
    final paths = (raw is List) ? raw.map((e) => e.toString()).toList() : <String>[];
    if (index < 0 || index >= paths.length) return;

    paths.removeAt(index);
    data['trackPaths'] = paths;
    data['updatedAt'] = DateTime.now().toIso8601String();
    await _db.savePlaylist(playlistId, data);
    notifyListeners();
  }

  Future<void> reorderPlaylistTrack(String playlistId, int oldIndex, int newIndex) async {
    final data = _db.getPlaylist(playlistId);
    if (data == null) return;

    final raw = data['trackPaths'];
    final paths = (raw is List) ? raw.map((e) => e.toString()).toList() : <String>[];
    if (oldIndex < 0 || oldIndex >= paths.length) return;

    final item = paths.removeAt(oldIndex);
    paths.insert(newIndex.clamp(0, paths.length), item);
    data['trackPaths'] = paths;
    data['updatedAt'] = DateTime.now().toIso8601String();
    await _db.savePlaylist(playlistId, data);
    notifyListeners();
  }

  List<FileItem> resolvePlaylistTracks(Playlist playlist) {
    final allAudio = {for (final f in audioFiles) f.path: f};
    return playlist.trackPaths
        .map((p) => allAudio[p])
        .whereType<FileItem>()
        .toList();
  }

  // ── Helpers ──

  String _parentPath(String filePath) {
    final lastSlash = filePath.lastIndexOf('/');
    return lastSlash > 0 ? filePath.substring(0, lastSlash) : '/';
  }
}
