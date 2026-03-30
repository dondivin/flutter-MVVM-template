import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/components/file_tile.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/views/files/file_category_viewmodel.dart';

class FileCategoryView extends StackedView<FileCategoryViewModel> {
  final FileCategory category;
  const FileCategoryView({super.key, required this.category});

  @override
  Widget builder(BuildContext context, FileCategoryViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final neuTheme = NeumorphicTheme.currentTheme(context);

    return Scaffold(
      backgroundColor: neuTheme.baseColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(viewModel, theme),
            _buildToolBar(viewModel, theme),
            Expanded(
              child: viewModel.files.isEmpty
                  ? _buildEmpty(theme)
                  : viewModel.viewMode == ViewMode.grid
                      ? _buildGrid(viewModel)
                      : _buildList(viewModel),
            ),
            if (viewModel.isSelectMode && viewModel.selectedCount > 0)
              _buildSelectionBar(viewModel, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(FileCategoryViewModel viewModel, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          NeumorphicButton(
            onPressed: viewModel.goBack,
            style: const NeumorphicStyle(
              depth: 3,
              intensity: 0.5,
              boxShape: NeumorphicBoxShape.circle(),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(Icons.arrow_back_ios_new_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.label,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${viewModel.files.length} files',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                ),
              ],
            ),
          ),
          NeumorphicButton(
            onPressed: viewModel.toggleSelectMode,
            style: NeumorphicStyle(
              depth: viewModel.isSelectMode ? -2 : 3,
              intensity: 0.5,
              boxShape: const NeumorphicBoxShape.circle(),
            ),
            padding: const EdgeInsets.all(10),
            child: Icon(
              viewModel.isSelectMode ? Icons.close_rounded : Icons.checklist_rounded,
              color: viewModel.isSelectMode ? Colors.red : theme.colorScheme.primary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolBar(FileCategoryViewModel viewModel, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          NeumorphicButton(
            onPressed: viewModel.toggleViewMode,
            style: const NeumorphicStyle(
              depth: 2,
              intensity: 0.5,
              boxShape: NeumorphicBoxShape.circle(),
            ),
            padding: const EdgeInsets.all(8),
            child: Icon(
              viewModel.viewMode == ViewMode.grid
                  ? Icons.view_list_rounded
                  : Icons.grid_view_rounded,
              size: 18,
              color: theme.colorScheme.primary,
            ),
          ),
          const Spacer(),
          PopupMenuButton<SortMode>(
            onSelected: viewModel.setSortMode,
            itemBuilder: (_) => [
              _sortItem(SortMode.dateDesc, 'Newest first', viewModel.sortMode),
              _sortItem(SortMode.dateAsc, 'Oldest first', viewModel.sortMode),
              _sortItem(SortMode.nameAsc, 'Name A-Z', viewModel.sortMode),
              _sortItem(SortMode.nameDesc, 'Name Z-A', viewModel.sortMode),
              _sortItem(SortMode.sizeDesc, 'Largest first', viewModel.sortMode),
              _sortItem(SortMode.sizeAsc, 'Smallest first', viewModel.sortMode),
            ],
            child: Neumorphic(
              style: const NeumorphicStyle(depth: 2, intensity: 0.5),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sort_rounded, size: 16, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    _sortLabel(viewModel.sortMode),
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          if (viewModel.isSelectMode) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: viewModel.selectedCount == viewModel.files.length
                  ? viewModel.deselectAll
                  : viewModel.selectAll,
              child: Text(
                viewModel.selectedCount == viewModel.files.length ? 'Deselect All' : 'Select All',
                style: TextStyle(fontSize: 12, color: theme.colorScheme.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildList(FileCategoryViewModel viewModel) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: viewModel.files.length,
      itemBuilder: (context, index) {
        final file = viewModel.files[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: FileTile(
            file: file,
            selectable: viewModel.isSelectMode,
            onSelect: () => viewModel.toggleFileSelection(file),
            onLongPress: () {
              if (!viewModel.isSelectMode) {
                viewModel.toggleSelectMode();
                viewModel.toggleFileSelection(file);
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildGrid(FileCategoryViewModel viewModel) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemCount: viewModel.files.length,
      itemBuilder: (context, index) {
        final file = viewModel.files[index];
        return FileGridTile(
          file: file,
          selectable: viewModel.isSelectMode,
          onSelect: () => viewModel.toggleFileSelection(file),
          onLongPress: () {
            if (!viewModel.isSelectMode) {
              viewModel.toggleSelectMode();
              viewModel.toggleFileSelection(file);
            }
          },
        );
      },
    );
  }

  Widget _buildSelectionBar(FileCategoryViewModel viewModel, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Text(
              '${viewModel.selectedCount} selected',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '(${viewModel.selectedSizeFormatted})',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () {
                // Will navigate to transfer/send flow
              },
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Share'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.folder_open_rounded, size: 64, color: theme.hintColor),
          const SizedBox(height: 16),
          Text(
            'No ${category.label.toLowerCase()} found',
            style: theme.textTheme.titleMedium?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }

  PopupMenuEntry<SortMode> _sortItem(SortMode mode, String label, SortMode current) {
    return PopupMenuItem(
      value: mode,
      child: Row(
        children: [
          if (current == mode) const Icon(Icons.check, size: 16) else const SizedBox(width: 16),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  String _sortLabel(SortMode mode) {
    switch (mode) {
      case SortMode.nameAsc:
        return 'Name A-Z';
      case SortMode.nameDesc:
        return 'Name Z-A';
      case SortMode.dateDesc:
        return 'Newest';
      case SortMode.dateAsc:
        return 'Oldest';
      case SortMode.sizeDesc:
        return 'Largest';
      case SortMode.sizeAsc:
        return 'Smallest';
    }
  }

  @override
  FileCategoryViewModel viewModelBuilder(BuildContext context) =>
      FileCategoryViewModel(category: category);

  @override
  void onViewModelReady(FileCategoryViewModel viewModel) => viewModel.initialise();
}
