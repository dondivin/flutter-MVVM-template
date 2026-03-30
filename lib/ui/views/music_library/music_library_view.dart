import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/common/components/file_tile.dart';
import 'package:fileshare/ui/common/components/neumorphic_tab_bar.dart';
import 'package:fileshare/ui/common/components/skeleton_loader.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/views/music_library/music_library_viewmodel.dart';

class MusicLibraryView extends StackedView<MusicLibraryViewModel> {
  const MusicLibraryView({super.key});

  @override
  Widget builder(BuildContext context, MusicLibraryViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: !viewModel.initialized && viewModel.isScanning
            ? _buildLoading()
            : Column(
                children: [
                  _buildHeader(viewModel, theme),
                  const SizedBox(height: 12),
                  _buildSearchBar(viewModel, theme),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: NeumorphicTabBar(
                      tabs: const ['Songs', 'Folders'],
                      onTabChanged: viewModel.setTab,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: viewModel.songs.isEmpty
                        ? _buildEmpty(theme)
                        : viewModel.currentTab == MusicTab.songs
                            ? _buildSongsList(viewModel, theme)
                            : _buildFoldersList(viewModel, theme),
                  ),
                  if (viewModel.isSelectMode && viewModel.selectedCount > 0)
                    _buildSelectionBar(viewModel, theme),
                ],
              ),
      ),
    );
  }

  Widget _buildHeader(MusicLibraryViewModel viewModel, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.music_note_rounded, color: Colors.purple, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Music',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${viewModel.totalSongs} songs · ${viewModel.totalSize}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                ),
              ],
            ),
          ),
          if (viewModel.isScanning)
            const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          if (!viewModel.isScanning) ...[
            if (viewModel.songs.isNotEmpty)
              IconButton(
                icon: Icon(Icons.shuffle_rounded, color: theme.colorScheme.primary),
                onPressed: viewModel.shuffleAll,
                tooltip: 'Shuffle All',
              ),
            PopupMenuButton<MusicSortMode>(
              onSelected: viewModel.setSortMode,
              icon: Icon(Icons.sort_rounded, color: theme.colorScheme.primary),
              itemBuilder: (_) => [
                _sortItem(MusicSortMode.nameAsc, 'Name A-Z', viewModel.sortMode),
                _sortItem(MusicSortMode.nameDesc, 'Name Z-A', viewModel.sortMode),
                _sortItem(MusicSortMode.dateDesc, 'Newest', viewModel.sortMode),
                _sortItem(MusicSortMode.sizeDesc, 'Largest', viewModel.sortMode),
              ],
            ),
            IconButton(
              icon: Icon(
                viewModel.isSelectMode ? Icons.close_rounded : Icons.checklist_rounded,
                color: viewModel.isSelectMode ? Colors.red : theme.colorScheme.primary,
              ),
              onPressed: viewModel.toggleSelectMode,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchBar(MusicLibraryViewModel viewModel, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AdaptiveNeu(
        style: const NeumorphicStyle(depth: -3, intensity: 0.6),
        child: TextField(
          onChanged: viewModel.onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search music...',
            hintStyle: TextStyle(color: theme.hintColor),
            prefixIcon: Icon(Icons.search_rounded, color: theme.hintColor),
            suffixIcon: viewModel.isSearching
                ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: viewModel.clearSearch)
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildSongsList(MusicLibraryViewModel viewModel, ThemeData theme) {
    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: viewModel.songs.length,
        itemBuilder: (context, index) {
          final song = viewModel.songs[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _SongTile(
              file: song,
              index: index + 1,
              selectable: viewModel.isSelectMode,
              onTap: () => viewModel.playSong(song),
              onLongPress: () {
                if (!viewModel.isSelectMode) viewModel.toggleSelectMode();
                viewModel.toggleSelection(song);
              },
              onSelect: () => viewModel.toggleSelection(song),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFoldersList(MusicLibraryViewModel viewModel, ThemeData theme) {
    final folders = viewModel.songsByFolder;
    final folderNames = folders.keys.toList();

    return RefreshIndicator(
      onRefresh: viewModel.refresh,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: folderNames.length,
        itemBuilder: (context, index) {
          final folder = folderNames[index];
          final songs = folders[folder]!;
          return _FolderCard(
            folderName: folder,
            songCount: songs.length,
            songs: songs,
            theme: theme,
          );
        },
      ),
    );
  }

  Widget _buildSelectionBar(MusicLibraryViewModel viewModel, ThemeData theme) {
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
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('Play'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Share'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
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
                color: Colors.purple.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.music_off_rounded, size: 64, color: Colors.purple),
            ),
            const SizedBox(height: 24),
            Text('No Music Found', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              'Audio files on your device will appear here.\nSupports MP3, FLAC, AAC, WAV, OGG, and more.',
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
          SkeletonCard(height: 56),
          SizedBox(height: 8),
          SkeletonCard(height: 56),
          SizedBox(height: 8),
          SkeletonCard(height: 56),
          SizedBox(height: 8),
          SkeletonCard(height: 56),
          SizedBox(height: 8),
          SkeletonCard(height: 56),
        ],
      ),
    );
  }

  PopupMenuEntry<MusicSortMode> _sortItem(MusicSortMode mode, String label, MusicSortMode current) {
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

  @override
  MusicLibraryViewModel viewModelBuilder(BuildContext context) => MusicLibraryViewModel();

  @override
  void onViewModelReady(MusicLibraryViewModel viewModel) => viewModel.initialise();
}

class _SongTile extends StatelessWidget {
  final FileItem file;
  final int index;
  final bool selectable;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSelect;

  const _SongTile({
    required this.file,
    required this.index,
    this.selectable = false,
    this.onTap,
    this.onLongPress,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AdaptiveNeu(
      style: NeumorphicStyle(
        depth: file.isSelected ? -2 : 2,
        intensity: 0.5,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
        color: file.isSelected ? theme.colorScheme.primary.withValues(alpha: 0.06) : null,
      ),
      child: InkWell(
        onTap: selectable ? onSelect : onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // Album art placeholder
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withValues(alpha: 0.2),
                      Colors.deepPurple.withValues(alpha: 0.3),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    Icons.music_note_rounded,
                    color: Colors.purple.shade300,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _cleanSongName(file.name),
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          file.formattedSize,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                        ),
                        if (file.formattedDuration != null) ...[
                          Text(' · ', style: TextStyle(color: theme.hintColor)),
                          Text(
                            file.formattedDuration!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.purple,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        Text(' · ', style: TextStyle(color: theme.hintColor)),
                        Text(
                          file.extension.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (selectable)
                Icon(
                  file.isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  color: file.isSelected ? theme.colorScheme.primary : theme.hintColor,
                  size: 22,
                )
              else
                Icon(Icons.more_vert_rounded, color: theme.hintColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _cleanSongName(String name) {
    // Remove file extension from display name
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }
}

class _FolderCard extends StatefulWidget {
  final String folderName;
  final int songCount;
  final List<FileItem> songs;
  final ThemeData theme;

  const _FolderCard({
    required this.folderName,
    required this.songCount,
    required this.songs,
    required this.theme,
  });

  @override
  State<_FolderCard> createState() => _FolderCardState();
}

class _FolderCardState extends State<_FolderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: 2,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
        ),
        child: Column(
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.purple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.folder_rounded, color: Colors.purple, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.folderName,
                            style: widget.theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${widget.songCount} songs',
                            style: widget.theme.textTheme.bodySmall?.copyWith(color: widget.theme.hintColor),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _expanded ? 0.25 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(Icons.chevron_right_rounded, color: widget.theme.hintColor),
                    ),
                  ],
                ),
              ),
            ),
            if (_expanded)
              ...widget.songs.map((song) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FileTile(file: song),
                  )),
            if (_expanded) const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
