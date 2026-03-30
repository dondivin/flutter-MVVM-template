import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/services/music_library_service.dart';
import 'package:fileshare/ui/views/audio/album_detail_view.dart';
import 'package:fileshare/ui/views/audio/artist_detail_viewmodel.dart';

class ArtistDetailView extends StackedView<ArtistDetailViewModel> {
  final ArtistInfo artist;

  const ArtistDetailView({super.key, required this.artist});

  @override
  Widget builder(BuildContext context, ArtistDetailViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final accent = adaptiveAccent(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context, theme, accent, viewModel)),
          SliverToBoxAdapter(child: _buildActions(viewModel, theme, accent)),
          if (viewModel.albums.length > 1)
            SliverToBoxAdapter(child: _buildAlbumsSection(context, viewModel, theme, accent)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'All Songs (${viewModel.trackCount})',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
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

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    Color accent,
    ArtistDetailViewModel viewModel,
  ) {
    final initial = viewModel.artistName.isNotEmpty ? viewModel.artistName[0].toUpperCase() : '?';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: 0.18),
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
                style: const NeumorphicStyle(
                  depth: 6,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.circle(),
                ),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accent.withValues(alpha: 0.3),
                        Colors.deepPurple.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: accent.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                viewModel.artistName,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                '${viewModel.albumCount} albums · ${viewModel.trackCount} songs · ${viewModel.totalDuration}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(ArtistDetailViewModel viewModel, ThemeData theme, Color accent) {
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

  Widget _buildAlbumsSection(
    BuildContext context,
    ArtistDetailViewModel viewModel,
    ThemeData theme,
    Color accent,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            'Albums',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: viewModel.albums.length,
            itemBuilder: (context, index) {
              final album = viewModel.albums[index];
              return _AlbumCard(
                album: album,
                accent: accent,
                theme: theme,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AlbumDetailView(album: album)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTrackTile(
    BuildContext context,
    int index,
    ArtistDetailViewModel viewModel,
    ThemeData theme,
    Color accent,
  ) {
    final track = viewModel.allTracks[index];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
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
                      Text(
                        '${track.formattedSize} · ${track.extension.toUpperCase()}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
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
  ArtistDetailViewModel viewModelBuilder(BuildContext context) => ArtistDetailViewModel();

  @override
  void onViewModelReady(ArtistDetailViewModel viewModel) => viewModel.init(artist);
}

class _AlbumCard extends StatelessWidget {
  final AlbumInfo album;
  final Color accent;
  final ThemeData theme;
  final VoidCallback onTap;

  const _AlbumCard({
    required this.album,
    required this.accent,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: AdaptiveNeuButton(
        onPressed: onTap,
        style: NeumorphicStyle(
          depth: 3,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
        ),
        child: SizedBox(
          width: 130,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 130,
                height: 90,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: 0.2),
                      Colors.deepPurple.withValues(alpha: 0.25),
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(Icons.folder_rounded, size: 36, color: accent.withValues(alpha: 0.6)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      album.name,
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${album.trackCount} songs',
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
