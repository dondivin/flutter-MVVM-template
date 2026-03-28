import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/file_scanner_service.dart';

enum SortMode { nameAsc, nameDesc, dateDesc, dateAsc, sizeDesc, sizeAsc }

enum ViewMode { list, grid }

class FileCategoryViewModel extends AppBaseViewModel {
  final _scanner = locator<FileScannerService>();
  final FileCategory category;

  FileCategoryViewModel({required this.category});

  SortMode _sortMode = SortMode.dateDesc;
  SortMode get sortMode => _sortMode;

  ViewMode _viewMode = ViewMode.list;
  ViewMode get viewMode => _viewMode;

  bool _isSelectMode = false;
  bool get isSelectMode => _isSelectMode;

  List<FileItem> _files = [];
  List<FileItem> get files => _files;

  final Set<String> _selectedPaths = {};
  int get selectedCount => _selectedPaths.length;
  int get selectedTotalBytes => _files
      .where((f) => _selectedPaths.contains(f.path))
      .fold<int>(0, (sum, f) => sum + f.sizeBytes);

  String get selectedSizeFormatted {
    final bytes = selectedTotalBytes;
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  List<ListenableServiceMixin> get listenableServices => [
        ...super.listenableServices,
        _scanner,
      ];

  void initialise() {
    _loadFiles();

    if (category == FileCategory.image || category == FileCategory.video) {
      _viewMode = ViewMode.grid;
    }
  }

  void _loadFiles() {
    _files = _scanner.getFilesByCategory(category);
    _applySorting();
    rebuildUi();
  }

  void setSortMode(SortMode mode) {
    _sortMode = mode;
    _applySorting();
    rebuildUi();
  }

  void toggleViewMode() {
    _viewMode = _viewMode == ViewMode.list ? ViewMode.grid : ViewMode.list;
    rebuildUi();
  }

  void toggleSelectMode() {
    _isSelectMode = !_isSelectMode;
    if (!_isSelectMode) {
      _selectedPaths.clear();
      _files = _files.map((f) => f.copyWith(isSelected: false)).toList();
    }
    rebuildUi();
  }

  void toggleFileSelection(FileItem file) {
    if (_selectedPaths.contains(file.path)) {
      _selectedPaths.remove(file.path);
    } else {
      _selectedPaths.add(file.path);
    }
    _files = _files
        .map((f) => f.copyWith(isSelected: _selectedPaths.contains(f.path)))
        .toList();
    rebuildUi();
  }

  void selectAll() {
    _selectedPaths.addAll(_files.map((f) => f.path));
    _files = _files.map((f) => f.copyWith(isSelected: true)).toList();
    rebuildUi();
  }

  void deselectAll() {
    _selectedPaths.clear();
    _files = _files.map((f) => f.copyWith(isSelected: false)).toList();
    rebuildUi();
  }

  List<FileItem> getSelectedFiles() {
    return _files.where((f) => _selectedPaths.contains(f.path)).toList();
  }

  void _applySorting() {
    switch (_sortMode) {
      case SortMode.nameAsc:
        _files.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortMode.nameDesc:
        _files.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case SortMode.dateDesc:
        _files.sort((a, b) => b.modified.compareTo(a.modified));
        break;
      case SortMode.dateAsc:
        _files.sort((a, b) => a.modified.compareTo(b.modified));
        break;
      case SortMode.sizeDesc:
        _files.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
        break;
      case SortMode.sizeAsc:
        _files.sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));
        break;
    }
  }

  void goBack() {
    navigationService.back();
  }
}
