import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';
import 'package:fileshare/ui/services/music_library_service.dart';
import 'package:fileshare/ui/views/audio/album_detail_viewmodel.dart';

class AlbumDetailView extends StackedView<AlbumDetailViewModel> {
  final AlbumInfo album;

  const AlbumDetailView({super.key, required this.album});

  @override
  Widget builder(BuildContext context, AlbumDetailViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final accent = adaptiveAccent(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHero(context, theme, accent, viewModel)),
          SliverToBoxAdapter(child: _buildActions(viewModel, theme, accent)),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildTrackTile(context, index, viewModel, theme, accent),
              childCount: viewModel.trackCount,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, ThemeData theme, Color accent, AlbumDetailViewModel viewModel) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.2),
            adaptiveBackground(context),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 12),
              AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 6,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
                ),
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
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
                    child: Icon(Icons.folder_rounded, size: 72, color: accent.withValues(alpha: 0.6)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                viewModel.albumName,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                '${viewModel.trackCount} tracks · ${viewModel.formattedDuration} · ${viewModel.totalSize}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(AlbumDetailViewModel viewModel, ThemeData theme, Color accent) {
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

  Widget _buildTrackTile(
    BuildContext context,
    int index,
    AlbumDetailViewModel viewModel,
    ThemeData theme,
    Color accent,
  ) {
    final track = viewModel.tracks[index];
    final isCurrent = viewModel.isCurrentAlbumPlaying &&
        locator<AudioPlayerService>().currentTrack?.path == track.path;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: isCurrent ? -2 : 2,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
          color: isCurrent ? accent.withValues(alpha: 0.06) : null,
        ),
        child: InkWell(
          onTap: () => viewModel.playTrack(index),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: isCurrent
                      ? Icon(Icons.equalizer_rounded, color: accent, size: 20)
                      : Text(
                          '${index + 1}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.hintColor,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        viewModel.cleanTrackName(track.name),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isCurrent ? accent : null,
                        ),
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
                Icon(Icons.play_arrow_rounded, color: theme.hintColor.withValues(alpha: 0.5), size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  AlbumDetailViewModel viewModelBuilder(BuildContext context) => AlbumDetailViewModel();

  @override
  void onViewModelReady(AlbumDetailViewModel viewModel) => viewModel.init(album);
}
