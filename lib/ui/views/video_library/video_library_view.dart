import 'dart:io';

import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/common/components/skeleton_loader.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/views/video_library/video_library_viewmodel.dart';
import 'package:timeago/timeago.dart' as timeago;

class VideoLibraryView extends StackedView<VideoLibraryViewModel> {
  const VideoLibraryView({super.key});

  @override
  Widget builder(BuildContext context, VideoLibraryViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: !viewModel.initialized && viewModel.isScanning
            ? _buildLoading()
            : viewModel.videos.isEmpty
                ? _buildEmpty(theme)
                : _buildContent(context, viewModel, theme),
      ),
    );
  }

  Widget _buildContent(BuildContext context, VideoLibraryViewModel viewModel, ThemeData theme) {
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(viewModel, theme),
                  const SizedBox(height: 16),
                  _buildSearchBar(viewModel, theme),
                  const SizedBox(height: 12),
                  _buildToolBar(viewModel, theme),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          // Video grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _VideoCard(
                  file: viewModel.videos[index],
                  selectable: viewModel.isSelectMode,
                  onTap: () {
                    viewModel.playVideo(viewModel.videos[index]);
                  },
                  onLongPress: () {
                    if (!viewModel.isSelectMode) {
                      viewModel.toggleSelectMode();
                    }
                    viewModel.toggleSelection(viewModel.videos[index]);
                  },
                  onSelect: () => viewModel.toggleSelection(viewModel.videos[index]),
                ),
                childCount: viewModel.videos.length,
              ),
            ),
          ),
          // Selection bar space
          if (viewModel.isSelectMode && viewModel.selectedCount > 0)
            const SliverToBoxAdapter(child: SizedBox(height: 70)),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildHeader(VideoLibraryViewModel viewModel, ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.videocam_rounded, color: Colors.red, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Videos',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${viewModel.totalVideos} videos · ${viewModel.totalSize}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
            ],
          ),
        ),
        if (viewModel.isScanning)
          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
        if (!viewModel.isScanning)
          IconButton(
            icon: Icon(
              viewModel.isSelectMode ? Icons.close_rounded : Icons.checklist_rounded,
              color: viewModel.isSelectMode ? Colors.red : theme.colorScheme.primary,
            ),
            onPressed: viewModel.toggleSelectMode,
          ),
      ],
    );
  }

  Widget _buildSearchBar(VideoLibraryViewModel viewModel, ThemeData theme) {
    return AdaptiveNeu(
      style: const NeumorphicStyle(depth: -3, intensity: 0.6),
      child: TextField(
        onChanged: viewModel.onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search videos...',
          hintStyle: TextStyle(color: theme.hintColor),
          prefixIcon: Icon(Icons.search_rounded, color: theme.hintColor),
          suffixIcon: viewModel.isSearching
              ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: viewModel.clearSearch)
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildToolBar(VideoLibraryViewModel viewModel, ThemeData theme) {
    return Row(
      children: [
        const Spacer(),
        PopupMenuButton<VideoSortMode>(
          onSelected: viewModel.setSortMode,
          itemBuilder: (_) => [
            _sortItem(VideoSortMode.dateDesc, 'Newest first', viewModel.sortMode),
            _sortItem(VideoSortMode.dateAsc, 'Oldest first', viewModel.sortMode),
            _sortItem(VideoSortMode.nameAsc, 'Name A-Z', viewModel.sortMode),
            _sortItem(VideoSortMode.sizeDesc, 'Largest first', viewModel.sortMode),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sort_rounded, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 4),
              Text(
                _sortLabel(viewModel.sortMode),
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Icon(Icons.arrow_drop_down, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.videocam_off_rounded, size: 64, color: Colors.red),
            ),
            const SizedBox(height: 24),
            Text('No Videos Found', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'Videos on your device will appear here.\nSupports MP4, MKV, AVI, MOV, and more.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16),
          SkeletonLine(width: 120, height: 24),
          SizedBox(height: 16),
          SkeletonLine(width: double.infinity, height: 44, borderRadius: 12),
          SizedBox(height: 16),
          Row(children: [
            Expanded(child: SkeletonCard(height: 180)),
            SizedBox(width: 10),
            Expanded(child: SkeletonCard(height: 180)),
          ]),
          SizedBox(height: 10),
          Row(children: [
            Expanded(child: SkeletonCard(height: 180)),
            SizedBox(width: 10),
            Expanded(child: SkeletonCard(height: 180)),
          ]),
        ],
      ),
    );
  }

  PopupMenuEntry<VideoSortMode> _sortItem(VideoSortMode mode, String label, VideoSortMode current) {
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

  String _sortLabel(VideoSortMode mode) {
    switch (mode) {
      case VideoSortMode.dateDesc: return 'Newest';
      case VideoSortMode.dateAsc: return 'Oldest';
      case VideoSortMode.nameAsc: return 'Name A-Z';
      case VideoSortMode.nameDesc: return 'Name Z-A';
      case VideoSortMode.sizeDesc: return 'Largest';
      case VideoSortMode.durationDesc: return 'Duration';
    }
  }

  @override
  VideoLibraryViewModel viewModelBuilder(BuildContext context) => VideoLibraryViewModel();

  @override
  void onViewModelReady(VideoLibraryViewModel viewModel) => viewModel.initialise();
}

class _VideoCard extends StatelessWidget {
  final FileItem file;
  final bool selectable;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSelect;

  const _VideoCard({
    required this.file,
    this.selectable = false,
    this.onTap,
    this.onLongPress,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: selectable ? onSelect : onTap,
      onLongPress: onLongPress,
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: file.isSelected ? -2 : 3,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
          color: file.isSelected ? theme.colorScheme.primary.withValues(alpha: 0.06) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                    child: file.thumbnailPath != null
                        ? Image.file(File(file.thumbnailPath!), fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder(theme))
                        : _placeholder(theme),
                  ),
                  // Play icon overlay
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                    ),
                  ),
                  // Duration badge
                  if (file.formattedDuration != null)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          file.formattedDuration!,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  // Selection indicator
                  if (selectable)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: file.isSelected ? theme.colorScheme.primary : Colors.black38,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          file.isSelected ? Icons.check : Icons.circle_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          file.formattedSize,
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
                        ),
                        const Spacer(),
                        Text(
                          timeago.format(file.modified),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(Icons.videocam_rounded, size: 40, color: theme.hintColor.withValues(alpha: 0.4)),
    );
  }
}
