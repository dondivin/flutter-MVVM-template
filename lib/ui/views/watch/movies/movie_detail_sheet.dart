import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:template_project/ui/views/watch/movies/movies_viewmodel.dart';

class MovieDetailSheet extends StatefulWidget {
  final MoviesViewModel viewModel;

  const MovieDetailSheet({super.key, required this.viewModel});

  @override
  State<MovieDetailSheet> createState() => _MovieDetailSheetState();
}

class _MovieDetailSheetState extends State<MovieDetailSheet> {
  YoutubePlayerController? _ytController;
  bool _showTrailer = false;

  MoviesViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    _ytController?.close();
    super.dispose();
  }

  void _playTrailer(String youtubeKey) {
    _ytController = YoutubePlayerController.fromVideoId(
      videoId: youtubeKey,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true,
      ),
    );
    setState(() => _showTrailer = true);
  }

  void _stopTrailer() {
    _ytController?.close();
    _ytController = null;
    setState(() => _showTrailer = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neuTheme = NeumorphicTheme.currentTheme(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedBuilder(
      animation: vm,
      builder: (context, _) {
        final movie = vm.selectedMovie;
        final loading = vm.isDetailLoading;

        return Container(
          height: screenHeight * 0.85,
          decoration: BoxDecoration(
            color: neuTheme.baseColor,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: loading || movie == null
              ? const Center(child: CircularProgressIndicator())
              : _buildContent(context, theme, neuTheme),
        );
      },
    );
  }

  Widget _buildContent(
      BuildContext context, ThemeData theme, NeumorphicThemeData neuTheme) {
    final movie = vm.selectedMovie!;

    return Column(
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            decoration: BoxDecoration(
              color: theme.hintColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_showTrailer && _ytController != null)
                  _buildTrailerPlayer()
                else
                  _buildBackdrop(theme, movie),

                const SizedBox(height: 16),

                Text(
                  movie.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    if (movie.voteAverage != null) ...[
                      Icon(Icons.star_rounded,
                          size: 18, color: Colors.amber.shade700),
                      const SizedBox(width: 4),
                      Text(
                        movie.voteAverage!.toStringAsFixed(1),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (movie.year.isNotEmpty) ...[
                      Icon(Icons.calendar_today,
                          size: 14, color: theme.hintColor),
                      const SizedBox(width: 4),
                      Text(movie.year,
                          style: TextStyle(color: theme.hintColor)),
                      const SizedBox(width: 12),
                    ],
                    if (movie.runtimeText.isNotEmpty) ...[
                      Icon(Icons.access_time,
                          size: 14, color: theme.hintColor),
                      const SizedBox(width: 4),
                      Text(movie.runtimeText,
                          style: TextStyle(color: theme.hintColor)),
                    ],
                  ],
                ),

                if (movie.genres.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: movie.genres
                        .map((g) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                g,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],

                const SizedBox(height: 16),

                if (movie.trailerYoutubeKey != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: NeumorphicButton(
                      onPressed: () {
                        if (_showTrailer) {
                          _stopTrailer();
                        } else {
                          _playTrailer(movie.trailerYoutubeKey!);
                        }
                      },
                      style: NeumorphicStyle(
                        depth: 4,
                        intensity: 0.6,
                        color: _showTrailer ? Colors.red.shade700 : null,
                        boxShape: NeumorphicBoxShape.roundRect(
                            BorderRadius.circular(12)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _showTrailer
                                  ? Icons.stop
                                  : Icons.play_circle_filled,
                              size: 24,
                              color: _showTrailer ? Colors.white : null,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _showTrailer
                                  ? 'Stop Trailer'
                                  : 'Watch Trailer',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _showTrailer ? Colors.white : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (movie.overview != null &&
                    movie.overview!.isNotEmpty) ...[
                  Text(
                    'Synopsis',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.6,
                      color: theme.textTheme.bodyMedium?.color
                          ?.withValues(alpha: 0.8),
                    ),
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBackdrop(ThemeData theme, dynamic movie) {
    final imageUrl = movie.backdropUrl ?? movie.posterUrl;
    if (imageUrl == null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.movie_rounded, size: 64, color: Colors.grey),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.3),
            child: const Center(child: CircularProgressIndicator()),
          ),
          errorWidget: (_, __, ___) => Container(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.3),
            child: const Center(
                child: Icon(Icons.broken_image, size: 48)),
          ),
        ),
      ),
    );
  }

  Widget _buildTrailerPlayer() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: YoutubePlayer(
          controller: _ytController!,
        ),
      ),
    );
  }
}
