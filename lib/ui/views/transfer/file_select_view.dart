import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/components/tween_animation_wrapper.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/transfer/file_select_viewmodel.dart';

class FileSelectView extends StackedView<FileSelectViewModel> {
  final String endpointId;
  const FileSelectView({super.key, required this.endpointId});

  @override
  Widget builder(
      BuildContext context, FileSelectViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      appBar: _buildAppBar(context, viewModel, theme),
      body: SafeArea(
        child: Column(
          children: [
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 100),
              child: _buildSearchBar(context, viewModel, theme),
            ),
            TweenAnimatedWrapper(
              delay: const Duration(milliseconds: 150),
              child: _buildTabBar(viewModel, theme),
            ),
            Expanded(
              child: viewModel.isScanning && !viewModel.initialized
                  ? const Center(child: CircularProgressIndicator())
                  : viewModel.displayedFiles.isEmpty
                      ? _buildEmpty(theme)
                      : _buildFileList(viewModel, theme),
            ),
            if (viewModel.selectedCount > 0)
              TweenAnimatedWrapper(
                delay: Duration.zero,
                child: _buildBottomBar(context, viewModel, theme),
              ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, FileSelectViewModel viewModel, ThemeData theme) {
    return AppBar(
      backgroundColor: adaptiveBackground(context),
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.iconTheme.color),
        onPressed: () => viewModel.navigationService.back(),
      ),
      title: Text(
        'Select Files',
        style:
            theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      actions: [
        if (viewModel.selectedCount > 0)
          TextButton(
            onPressed: viewModel.clearSelection,
            child: Text('Clear',
                style: TextStyle(color: Colors.red.shade400, fontSize: 13)),
          ),
        TextButton(
          onPressed: viewModel.selectAllInTab,
          child: Text('Select All',
              style:
                  TextStyle(color: theme.colorScheme.primary, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildSearchBar(
      BuildContext context, FileSelectViewModel viewModel, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: AdaptiveNeu(
        style: const NeumorphicStyle(depth: -3, intensity: 0.6),
        child: TextField(
          onChanged: viewModel.onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search files...',
            hintStyle: TextStyle(color: theme.hintColor),
            prefixIcon: Icon(Icons.search_rounded, color: theme.hintColor),
            suffixIcon: viewModel.isSearching
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: viewModel.clearSearch)
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBar(FileSelectViewModel viewModel, ThemeData theme) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: FileSelectTab.values.map((tab) {
          final isActive = viewModel.currentTab == tab;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AdaptiveNeuButton(
              onPressed: () => viewModel.setTab(tab),
              style: NeumorphicStyle(
                depth: isActive ? -2 : 3,
                intensity: 0.55,
                boxShape:
                    NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
                color: isActive
                    ? theme.colorScheme.primary.withValues(alpha: 0.1)
                    : null,
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Text(
                _tabLabel(tab),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? theme.colorScheme.primary
                      : theme.hintColor,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFileList(FileSelectViewModel viewModel, ThemeData theme) {
    final files = viewModel.displayedFiles;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      itemCount: files.length,
      itemBuilder: (context, index) => _FileSelectTile(
        file: files[index],
        onTap: () => viewModel.toggleSelection(files[index]),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.folder_open_rounded,
                size: 56, color: theme.hintColor.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: 16),
          Text('No files found',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Try a different category or search term',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.hintColor)),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context, FileSelectViewModel viewModel, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: adaptiveBackground(context),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${viewModel.selectedCount} files selected',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    viewModel.selectedTotalSize,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.hintColor),
                  ),
                ],
              ),
            ),
            AdaptiveNeuButton(
              onPressed: viewModel.startTransfer,
              style: NeumorphicStyle(
                depth: 4,
                intensity: 0.65,
                color: theme.colorScheme.primary,
                boxShape:
                    NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.send_rounded,
                      color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Send',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _tabLabel(FileSelectTab tab) {
    switch (tab) {
      case FileSelectTab.recent:
        return 'Recent';
      case FileSelectTab.images:
        return 'Images';
      case FileSelectTab.videos:
        return 'Videos';
      case FileSelectTab.music:
        return 'Music';
      case FileSelectTab.documents:
        return 'Documents';
    }
  }

  @override
  FileSelectViewModel viewModelBuilder(BuildContext context) =>
      FileSelectViewModel();

  @override
  void onViewModelReady(FileSelectViewModel viewModel) =>
      viewModel.init(endpointId);
}

// ─── File Tile ───────────────────────────────────────────────────────────────

class _FileSelectTile extends StatelessWidget {
  final FileItem file;
  final VoidCallback onTap;

  const _FileSelectTile({required this.file, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AdaptiveNeuButton(
        onPressed: onTap,
        style: NeumorphicStyle(
          depth: file.isSelected ? -2 : 3,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
          color: file.isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.05)
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _categoryColor(file.category).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _categoryIcon(file.category),
                color: _categoryColor(file.category),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${file.formattedSize} · ${file.extension.toUpperCase()}',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.hintColor, fontSize: 11),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: file.isSelected
                    ? theme.colorScheme.primary
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: file.isSelected
                      ? theme.colorScheme.primary
                      : theme.hintColor.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: file.isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(FileCategory cat) {
    switch (cat) {
      case FileCategory.image:
        return Icons.image_rounded;
      case FileCategory.video:
        return Icons.videocam_rounded;
      case FileCategory.audio:
        return Icons.music_note_rounded;
      case FileCategory.document:
        return Icons.description_rounded;
      case FileCategory.archive:
        return Icons.folder_zip_rounded;
      case FileCategory.other:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _categoryColor(FileCategory cat) {
    switch (cat) {
      case FileCategory.image:
        return const Color(0xFF2196F3);
      case FileCategory.video:
        return const Color(0xFFF44336);
      case FileCategory.audio:
        return const Color(0xFF9C27B0);
      case FileCategory.document:
        return const Color(0xFFFF9800);
      case FileCategory.archive:
        return const Color(0xFF607D8B);
      case FileCategory.other:
        return const Color(0xFF795548);
    }
  }
}
