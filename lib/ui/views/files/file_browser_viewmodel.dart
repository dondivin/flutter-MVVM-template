import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/app/app.router.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';

class FileBrowserViewModel extends AppBaseViewModel {
  final _scanner = locator<FileScannerService>();

  bool get isScanning => _scanner.isScanning;
  StorageInfo? get storageInfo => _scanner.storageInfo;
  Map<FileCategory, FileGroup> get fileGroups => _scanner.fileGroups;
  List<FileItem> get recentFiles => _scanner.recentFiles;

  bool _permissionGranted = false;
  bool get permissionGranted => _permissionGranted;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;
  List<FileItem> _searchResults = [];
  List<FileItem> get searchResults => _searchResults;
  bool get isSearching => _searchQuery.isNotEmpty;

  int get totalFileCount =>
      fileGroups.values.fold<int>(0, (sum, g) => sum + g.fileCount);

  /// Categories sorted by file count (descending), excluding empty ones.
  List<FileCategory> get sortedCategories {
    final entries = fileGroups.entries.where((e) => e.value.fileCount > 0).toList()
      ..sort((a, b) => b.value.fileCount.compareTo(a.value.fileCount));
    return entries.map((e) => e.key).toList();
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _scanner,
      ];

  Future<void> initialise() async {
    _permissionGranted = await _scanner.requestPermissions();
    if (_permissionGranted) {
      await _scanner.scanFiles();
    }
    rebuildUi();
  }

  Future<void> rescan() async {
    await _scanner.scanFiles();
    rebuildUi();
  }

  Future<void> requestPermission() async {
    _permissionGranted = await _scanner.requestPermissions();
    if (_permissionGranted) {
      await _scanner.scanFiles();
    }
    rebuildUi();
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = _scanner.searchFiles(query);
    }
    rebuildUi();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    rebuildUi();
  }

  void openCategory(FileCategory category) {
    navigationService.navigateToFileCategoryView(category: category);
  }
}
