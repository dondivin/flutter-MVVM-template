import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';
import 'package:fileshare/ui/services/video_player_service.dart';
import 'package:fileshare/ui/views/video_player/video_player_view.dart';

enum VideoSortMode { dateDesc, dateAsc, nameAsc, nameDesc, sizeDesc, durationDesc }

class VideoLibraryViewModel extends AppBaseViewModel {
  final _scanner = locator<FileScannerService>();

  bool _initialized = false;
  bool get initialized => _initialized;

  VideoSortMode _sortMode = VideoSortMode.dateDesc;
  VideoSortMode get sortMode => _sortMode;

  List<FileItem> _videos = [];
  List<FileItem> get videos => _videos;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.isNotEmpty;

  bool get isScanning => _scanner.isScanning;

  bool _isSelectMode = false;
  bool get isSelectMode => _isSelectMode;

  final Set<String> _selectedPaths = {};
  int get selectedCount => _selectedPaths.length;

  // Group videos by folder
  Map<String, List<FileItem>> get videosByFolder {
    final grouped = <String, List<FileItem>>{};
    for (final v in _videos) {
      final parts = v.path.split('/');
      final folder = parts.length > 1 ? parts[parts.length - 2] : 'Unknown';
      grouped.putIfAbsent(folder, () => []).add(v);
    }
    return grouped;
  }

  int get totalVideos => _videos.length;
  String get totalSize {
    final bytes = _videos.fold<int>(0, (s, f) => s + f.sizeBytes);
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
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
    _loadVideos();
    _initialized = true;
    rebuildUi();
  }

  void _loadVideos() {
    _videos = _scanner.getFilesByCategory(FileCategory.video);
    _applySorting();
  }

  void setSortMode(VideoSortMode mode) {
    _sortMode = mode;
    _applySorting();
    rebuildUi();
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _loadVideos();
    } else {
      final lower = query.toLowerCase();
      _videos = _scanner
          .getFilesByCategory(FileCategory.video)
          .where((f) => f.name.toLowerCase().contains(lower))
          .toList();
    }
    rebuildUi();
  }

  void clearSearch() {
    _searchQuery = '';
    _loadVideos();
    rebuildUi();
  }

  void toggleSelectMode() {
    _isSelectMode = !_isSelectMode;
    if (!_isSelectMode) {
      _selectedPaths.clear();
      _videos = _videos.map((f) => f.copyWith(isSelected: false)).toList();
    }
    rebuildUi();
  }

  void toggleSelection(FileItem file) {
    if (_selectedPaths.contains(file.path)) {
      _selectedPaths.remove(file.path);
    } else {
      _selectedPaths.add(file.path);
    }
    _videos = _videos
        .map((f) => f.copyWith(isSelected: _selectedPaths.contains(f.path)))
        .toList();
    rebuildUi();
  }

  Future<void> refresh() async {
    await _scanner.scanFiles();
    _loadVideos();
    rebuildUi();
  }

  Future<void> playVideo(FileItem file) async {
    await locator<VideoPlayerService>().openFile(file);
    navigationService.navigateWithTransition(
      const VideoPlayerView(),
      routeName: '/video-player-view',
    );
  }

  Future<void> playVideoFromList(List<FileItem> files, int index) async {
    await locator<VideoPlayerService>().openPlaylist(files, index);
    navigationService.navigateWithTransition(
      const VideoPlayerView(),
      routeName: '/video-player-view',
    );
  }

  void _applySorting() {
    switch (_sortMode) {
      case VideoSortMode.dateDesc:
        _videos.sort((a, b) => b.modified.compareTo(a.modified));
        break;
      case VideoSortMode.dateAsc:
        _videos.sort((a, b) => a.modified.compareTo(b.modified));
        break;
      case VideoSortMode.nameAsc:
        _videos.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case VideoSortMode.nameDesc:
        _videos.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case VideoSortMode.sizeDesc:
        _videos.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
        break;
      case VideoSortMode.durationDesc:
        _videos.sort((a, b) => (b.durationMs ?? 0).compareTo(a.durationMs ?? 0));
        break;
    }
  }
}
