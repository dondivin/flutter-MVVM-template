import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/components/file_category_card.dart';
import 'package:fileshare/ui/common/components/file_tile.dart';
import 'package:fileshare/ui/common/components/skeleton_loader.dart';
import 'package:fileshare/ui/common/components/storage_usage_bar.dart';
import 'package:fileshare/ui/common/components/tween_animation_wrapper.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/views/files/file_browser_viewmodel.dart';

class FileBrowserView extends StackedView<FileBrowserViewModel> {
  const FileBrowserView({super.key});

  @override
  Widget builder(BuildContext context, FileBrowserViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final neuTheme = NeumorphicTheme.currentTheme(context);

    return Scaffold(
      backgroundColor: neuTheme.baseColor,
      body: SafeArea(
        child: viewModel.permissionGranted
            ? _buildContent(context, viewModel, theme)
            : _buildPermissionRequest(context, viewModel, theme),
      ),
    );
  }

  Widget _buildPermissionRequest(
    BuildContext context,
    FileBrowserViewModel viewModel,
    ThemeData theme,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open_rounded,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Access Your Files',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'To browse and share your files, we need permission to access photos, videos, and audio on your device.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.hintColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your files stay on your device and are never uploaded without your action.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 32),
            NeumorphicButton(
              onPressed: viewModel.requestPermission,
              style: NeumorphicStyle(
                depth: 4,
                intensity: 0.6,
                boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                color: theme.colorScheme.primary,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              child: const Text(
                'Grant Permission',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    FileBrowserViewModel viewModel,
    ThemeData theme,
  ) {
    if (viewModel.isScanning && viewModel.totalFileCount == 0) {
      return _buildScanningState(theme);
    }

    return RefreshIndicator(
      onRefresh: viewModel.rescan,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(viewModel, theme),
                  const SizedBox(height: 16),
                  _buildSearchBar(viewModel, theme),
                  const SizedBox(height: 16),
                  TweenAnimatedWrapper(
                    delay: const Duration(milliseconds: 100),
                    child: StorageUsageBar(storageInfo: viewModel.storageInfo),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          if (viewModel.isSearching) ...[
            _buildSearchResults(viewModel, theme),
          ] else ...[
            _buildCategoryGrid(viewModel, theme),
            _buildRecentFilesHeader(viewModel, theme),
            _buildRecentFilesList(viewModel, theme),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildHeader(FileBrowserViewModel viewModel, ThemeData theme) {
    return Row(
      children: [
        Icon(Icons.folder_rounded, color: theme.colorScheme.primary, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Files',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (viewModel.totalFileCount > 0)
                Text(
                  '${viewModel.totalFileCount} files on device',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                ),
            ],
          ),
        ),
        if (viewModel.isScanning)
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }

  Widget _buildSearchBar(FileBrowserViewModel viewModel, ThemeData theme) {
    return Neumorphic(
      style: NeumorphicStyle(
        depth: -3,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
      ),
      child: TextField(
        onChanged: viewModel.onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search files...',
          hintStyle: TextStyle(color: theme.hintColor),
          prefixIcon: Icon(Icons.search_rounded, color: theme.hintColor),
          suffixIcon: viewModel.isSearching
              ? IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: viewModel.clearSearch,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildCategoryGrid(FileBrowserViewModel viewModel, ThemeData theme) {
    final categories = viewModel.sortedCategories;
    if (categories.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.0,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final category = categories[index];
            final group = viewModel.fileGroups[category]!;
            return TweenAnimatedWrapper(
              delay: Duration(milliseconds: 100 + index * 80),
              child: FileCategoryCard(
                category: category,
                fileCount: group.fileCount,
                formattedSize: group.formattedSize,
                onTap: () => viewModel.openCategory(category),
              ),
            );
          },
          childCount: categories.length,
        ),
      ),
    );
  }

  Widget _buildRecentFilesHeader(FileBrowserViewModel viewModel, ThemeData theme) {
    if (viewModel.recentFiles.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Row(
          children: [
            Text(
              'Recent Files',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Text(
              '${viewModel.recentFiles.length} files',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentFilesList(FileBrowserViewModel viewModel, ThemeData theme) {
    final files = viewModel.recentFiles;
    if (files.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final displayFiles = files.take(20).toList();

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FileTile(file: displayFiles[index]),
            );
          },
          childCount: displayFiles.length,
        ),
      ),
    );
  }

  Widget _buildSearchResults(FileBrowserViewModel viewModel, ThemeData theme) {
    final results = viewModel.searchResults;

    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.search_off_rounded, size: 48, color: theme.hintColor),
              const SizedBox(height: 12),
              Text(
                'No files found for "${viewModel.searchQuery}"',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FileTile(file: results[index]),
            );
          },
          childCount: results.length > 100 ? 100 : results.length,
        ),
      ),
    );
  }

  Widget _buildScanningState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const Row(
            children: [
              SkeletonCircle(size: 28),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 80, height: 22),
                    SizedBox(height: 6),
                    SkeletonLine(width: 140, height: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SkeletonLine(width: double.infinity, height: 44, borderRadius: 12),
          const SizedBox(height: 16),
          const SkeletonCard(height: 80),
          const SizedBox(height: 20),
          const Row(
            children: [
              Expanded(child: SkeletonCard(height: 130)),
              SizedBox(width: 14),
              Expanded(child: SkeletonCard(height: 130)),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(child: SkeletonCard(height: 130)),
              SizedBox(width: 14),
              Expanded(child: SkeletonCard(height: 130)),
            ],
          ),
          const SizedBox(height: 24),
          const SkeletonLine(width: 100, height: 18),
          const SizedBox(height: 12),
          for (int i = 0; i < 4; i++) ...[
            const SkeletonCard(height: 60),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  @override
  FileBrowserViewModel viewModelBuilder(BuildContext context) => FileBrowserViewModel();

  @override
  void onViewModelReady(FileBrowserViewModel viewModel) => viewModel.initialise();
}
