import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/playlist_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/audio/playlist_detail_viewmodel.dart';

class PlaylistDetailView extends StackedView<PlaylistDetailViewModel> {
  final Playlist playlist;

  const PlaylistDetailView({super.key, required this.playlist});

  @override
  Widget builder(BuildContext context, PlaylistDetailViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final accent = adaptiveAccent(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: Column(
        children: [
          _buildHeader(context, theme, accent, viewModel),
          _buildActions(context, viewModel, theme, accent),
          Expanded(
            child: viewModel.tracks.isEmpty
                ? _buildEmpty(theme)
                : _buildTrackList(context, viewModel, theme, accent),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTracksSheet(context, viewModel, theme),
        backgroundColor: accent,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    Color accent,
    PlaylistDetailViewModel viewModel,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.15),
            adaptiveBackground(context),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 20, 16),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded),
                    onPressed: () => _showRenameDialog(context, viewModel, theme),
                    tooltip: 'Rename',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 5,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(18)),
                ),
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accent.withValues(alpha: 0.25),
                        Colors.purple.withValues(alpha: 0.2),
                        Colors.deepPurple.withValues(alpha: 0.3),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(Icons.queue_music_rounded, size: 64, color: accent.withValues(alpha: 0.6)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                viewModel.playlistName,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                '${viewModel.trackCount} tracks · ${viewModel.totalDuration} · ${viewModel.totalSize}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    PlaylistDetailViewModel viewModel,
    ThemeData theme,
    Color accent,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: AdaptiveNeuButton(
              onPressed: viewModel.playAll,
              style: NeumorphicStyle(
                depth: 4,
                intensity: 0.5,
                color: accent,
                boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                  SizedBox(width: 8),
                  Text('Play All', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AdaptiveNeuButton(
              onPressed: viewModel.shufflePlay,
              style: NeumorphicStyle(
                depth: 4,
                intensity: 0.5,
                boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shuffle_rounded, color: accent, size: 22),
                  const SizedBox(width: 8),
                  Text('Shuffle', style: TextStyle(color: accent, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackList(
    BuildContext context,
    PlaylistDetailViewModel viewModel,
    ThemeData theme,
    Color accent,
  ) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: viewModel.tracks.length,
      onReorder: viewModel.reorderTrack,
      proxyDecorator: (child, index, animation) {
        return Material(
          elevation: 4,
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final track = viewModel.tracks[index];
        return _PlaylistTrackTile(
          key: ValueKey(track.path),
          track: track,
          index: index,
          viewModel: viewModel,
          theme: theme,
          accent: accent,
        );
      },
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
              child: const Icon(Icons.queue_music_rounded, size: 64, color: Colors.purple),
            ),
            const SizedBox(height: 24),
            Text(
              'No Tracks Yet',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap the + button to add songs to this playlist.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(
    BuildContext context,
    PlaylistDetailViewModel viewModel,
    ThemeData theme,
  ) {
    final controller = TextEditingController(text: viewModel.playlistName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Playlist name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              viewModel.renamePlaylist(controller.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddTracksSheet(
    BuildContext context,
    PlaylistDetailViewModel viewModel,
    ThemeData theme,
  ) {
    final available = viewModel.availableTracksToAdd;
    final selected = <FileItem>{};

    showModalBottomSheet(
      context: context,
      backgroundColor: adaptiveBackground(context),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              minChildSize: 0.4,
              maxChildSize: 0.9,
              expand: false,
              builder: (ctx, scrollController) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Text(
                            'Add Songs (${selected.length})',
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          if (selected.isNotEmpty)
                            FilledButton(
                              onPressed: () {
                                viewModel.addTracks(selected.toList());
                                Navigator.pop(ctx);
                              },
                              child: Text('Add ${selected.length}'),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: available.isEmpty
                          ? Center(
                              child: Text(
                                'No more songs to add',
                                style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                              ),
                            )
                          : ListView.builder(
                              controller: scrollController,
                              itemCount: available.length,
                              itemBuilder: (ctx, index) {
                                final track = available[index];
                                final isSelected = selected.contains(track);
                                return ListTile(
                                  leading: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.purple.withValues(alpha: 0.2),
                                          Colors.deepPurple.withValues(alpha: 0.3),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.music_note_rounded, color: Colors.purple, size: 20),
                                  ),
                                  title: Text(
                                    _cleanName(track.name),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(track.formattedSize),
                                  trailing: Icon(
                                    isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                    color: isSelected ? theme.colorScheme.primary : theme.hintColor,
                                  ),
                                  onTap: () {
                                    setSheetState(() {
                                      if (isSelected) {
                                        selected.remove(track);
                                      } else {
                                        selected.add(track);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  String _cleanName(String name) {
    final dotIndex = name.lastIndexOf('.');
    return dotIndex > 0 ? name.substring(0, dotIndex) : name;
  }

  @override
  PlaylistDetailViewModel viewModelBuilder(BuildContext context) => PlaylistDetailViewModel();

  @override
  void onViewModelReady(PlaylistDetailViewModel viewModel) => viewModel.init(playlist);
}

class _PlaylistTrackTile extends StatelessWidget {
  final FileItem track;
  final int index;
  final PlaylistDetailViewModel viewModel;
  final ThemeData theme;
  final Color accent;

  const _PlaylistTrackTile({
    super.key,
    required this.track,
    required this.index,
    required this.viewModel,
    required this.theme,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_${track.path}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.redAccent),
      ),
      onDismissed: (_) => viewModel.removeTrack(index),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: AdaptiveNeu(
          style: NeumorphicStyle(
            depth: 2,
            intensity: 0.5,
            boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
          ),
          child: InkWell(
            onTap: () => viewModel.playTrack(index),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.drag_handle_rounded, color: theme.hintColor, size: 22),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 42,
                    height: 42,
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
                      child: Icon(Icons.music_note_rounded, color: Colors.purple.shade300, size: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          viewModel.cleanTrackName(track.name),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              track.formattedSize,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                            ),
                            if (track.formattedDuration != null) ...[
                              Text(' · ', style: TextStyle(color: theme.hintColor)),
                              Text(
                                track.formattedDuration!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.purple,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
