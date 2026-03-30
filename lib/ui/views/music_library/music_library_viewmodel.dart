import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';

enum MusicSortMode { dateDesc, dateAsc, nameAsc, nameDesc, sizeDesc }
enum MusicTab { songs, folders }

class MusicLibraryViewModel extends AppBaseViewModel {
  final _scanner = locator<FileScannerService>();
  final _audio = locator<AudioPlayerService>();

  bool _initialized = false;
  bool get initialized => _initialized;

  MusicSortMode _sortMode = MusicSortMode.nameAsc;
  MusicSortMode get sortMode => _sortMode;

  MusicTab _currentTab = MusicTab.songs;
  MusicTab get currentTab => _currentTab;

  List<FileItem> _songs = [];
  List<FileItem> get songs => _songs;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.isNotEmpty;

  bool get isScanning => _scanner.isScanning;

  bool _isSelectMode = false;
  bool get isSelectMode => _isSelectMode;

  final Set<String> _selectedPaths = {};
  int get selectedCount => _selectedPaths.length;

  int get totalSongs => _songs.length;
  String get totalSize {
    final bytes = _songs.fold<int>(0, (s, f) => s + f.sizeBytes);
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String get totalDuration {
    final totalMs = _songs.fold<int>(0, (s, f) => s + (f.durationMs ?? 0));
    final hours = Duration(milliseconds: totalMs).inHours;
    final mins = Duration(milliseconds: totalMs).inMinutes.remainder(60);
    if (hours > 0) return '${hours}h ${mins}m';
    return '${mins}m';
  }

  Map<String, List<FileItem>> get songsByFolder {
    final grouped = <String, List<FileItem>>{};
    for (final s in _songs) {
      final parts = s.path.split('/');
      final folder = parts.length > 1 ? parts[parts.length - 2] : 'Unknown';
      grouped.putIfAbsent(folder, () => []).add(s);
    }
    return Map.fromEntries(
      grouped.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _scanner,
      ];

  Future<void> initialise() async {
    if (_scanner.allFiles.isEmpty) {
      final granted = await _scanner.requestPermissions();
      if (granted) await _scanner.scanFiles();
    }
    _loadSongs();
    _initialized = true;
    rebuildUi();
  }

  void _loadSongs() {
    _songs = _scanner.getFilesByCategory(FileCategory.audio);
    _applySorting();
  }

  void setTab(int index) {
    _currentTab = MusicTab.values[index];
    rebuildUi();
  }

  void setSortMode(MusicSortMode mode) {
    _sortMode = mode;
    _applySorting();
    rebuildUi();
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _loadSongs();
    } else {
      final lower = query.toLowerCase();
      _songs = _scanner
          .getFilesByCategory(FileCategory.audio)
          .where((f) => f.name.toLowerCase().contains(lower))
          .toList();
    }
    rebuildUi();
  }

  void clearSearch() {
    _searchQuery = '';
    _loadSongs();
    rebuildUi();
  }

  void toggleSelectMode() {
    _isSelectMode = !_isSelectMode;
    if (!_isSelectMode) {
      _selectedPaths.clear();
      _songs = _songs.map((f) => f.copyWith(isSelected: false)).toList();
    }
    rebuildUi();
  }

  void toggleSelection(FileItem file) {
    if (_selectedPaths.contains(file.path)) {
      _selectedPaths.remove(file.path);
    } else {
      _selectedPaths.add(file.path);
    }
    _songs = _songs
        .map((f) => f.copyWith(isSelected: _selectedPaths.contains(f.path)))
        .toList();
    rebuildUi();
  }

  Future<void> refresh() async {
    await _scanner.scanFiles();
    _loadSongs();
    rebuildUi();
  }

  Future<void> playSong(FileItem song) async {
    final index = _songs.indexOf(song);
    if (index >= 0) {
      await _audio.playFromList(_songs, index);
    } else {
      await _audio.playSingle(song);
    }
  }

  Future<void> playAllSongs() async {
    if (_songs.isEmpty) return;
    await _audio.setQueue(_songs, startIndex: 0);
  }

  Future<void> shuffleAll() async {
    if (_songs.isEmpty) return;
    await _audio.setQueue(_songs, startIndex: 0);
    if (!_audio.shuffleEnabled) await _audio.toggleShuffle();
  }

  void _applySorting() {
    switch (_sortMode) {
      case MusicSortMode.dateDesc:
        _songs.sort((a, b) => b.modified.compareTo(a.modified));
        break;
      case MusicSortMode.dateAsc:
        _songs.sort((a, b) => a.modified.compareTo(b.modified));
        break;
      case MusicSortMode.nameAsc:
        _songs.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case MusicSortMode.nameDesc:
        _songs.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case MusicSortMode.sizeDesc:
        _songs.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
        break;
    }
  }
}
