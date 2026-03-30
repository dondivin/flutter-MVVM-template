import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/constants/blocked_file_types.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';
import 'package:fileshare/ui/services/transfer_service.dart';

enum FileSelectTab { recent, images, videos, music, documents }

class FileSelectViewModel extends AppBaseViewModel {
  final _fileScanner = locator<FileScannerService>();
  final _transferService = locator<TransferService>();

  late String _endpointId;

  bool _initialized = false;
  bool get initialized => _initialized;

  bool get isScanning => _fileScanner.isScanning;

  FileSelectTab _currentTab = FileSelectTab.recent;
  FileSelectTab get currentTab => _currentTab;

  final Set<String> _selectedPaths = {};
  String _searchQuery = '';

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [connectivityService, _fileScanner];

  void init(String endpointId) {
    _endpointId = endpointId;
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    await _fileScanner.scanFiles();
    _initialized = true;
    notifyListeners();
  }

  void setTab(FileSelectTab tab) {
    _currentTab = tab;
    notifyListeners();
  }

  List<FileItem> get displayedFiles {
    List<FileItem> source;

    if (_searchQuery.isNotEmpty) {
      source = _fileScanner.searchFiles(_searchQuery);
    } else {
      switch (_currentTab) {
        case FileSelectTab.recent:
          source = _fileScanner.recentFiles;
        case FileSelectTab.images:
          source = _fileScanner.getFilesByCategory(FileCategory.image);
        case FileSelectTab.videos:
          source = _fileScanner.getFilesByCategory(FileCategory.video);
        case FileSelectTab.music:
          source = _fileScanner.getFilesByCategory(FileCategory.audio);
        case FileSelectTab.documents:
          source = _fileScanner.getFilesByCategory(FileCategory.document);
      }
    }

    return source
        .where((f) => !BlockedFileTypes.isBlocked(f.path))
        .map((f) => f.copyWith(isSelected: _selectedPaths.contains(f.path)))
        .toList();
  }

  void toggleSelection(FileItem file) {
    if (_selectedPaths.contains(file.path)) {
      _selectedPaths.remove(file.path);
    } else {
      _selectedPaths.add(file.path);
    }
    notifyListeners();
  }

  void selectAllInTab() {
    for (final file in displayedFiles) {
      _selectedPaths.add(file.path);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedPaths.clear();
    notifyListeners();
  }

  int get selectedCount => _selectedPaths.length;

  List<FileItem> get selectedFiles {
    return _fileScanner.allFiles
        .where((f) => _selectedPaths.contains(f.path))
        .toList();
  }

  String get selectedTotalSize {
    final bytes = selectedFiles.fold<int>(0, (sum, f) => sum + f.sizeBytes);
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  bool get isSearching => _searchQuery.isNotEmpty;

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> startTransfer() async {
    if (selectedFiles.isEmpty) return;
    await _transferService.sendFiles(selectedFiles, _endpointId);
    navigationService.back();
    // Transfer progress view will be triggered reactively from the home/transfer hub
  }
}
