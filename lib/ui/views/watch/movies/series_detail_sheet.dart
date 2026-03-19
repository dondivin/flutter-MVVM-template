import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:template_project/ui/views/watch/movies/movies_viewmodel.dart';

class SeriesDetailSheet extends StatefulWidget {
  final MoviesViewModel viewModel;

  const SeriesDetailSheet({super.key, required this.viewModel});

  @override
  State<SeriesDetailSheet> createState() => _SeriesDetailSheetState();
}

class _SeriesDetailSheetState extends State<SeriesDetailSheet> {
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
        final show = vm.selectedSeries;
        final loading = vm.isDetailLoading;

        return Container(
          height: screenHeight * 0.85,
          decoration: BoxDecoration(
            color: neuTheme.baseColor,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: loading || show == null
              ? const Center(child: CircularProgressIndicator())
              : _buildContent(context, theme, neuTheme),
        );
      },
    );
  }

  Widget _buildContent(
      BuildContext context, ThemeData theme, NeumorphicThemeData neuTheme) {
    final show = vm.selectedSeries!;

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
                  _buildBackdrop(theme, show),

                const SizedBox(height: 16),

                Text(
                  show.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 8),

                // Meta row
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    if (show.voteAverage != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded,
                              size: 18, color: Colors.amber.shade700),
                          const SizedBox(width: 4),
                          Text(
                            show.voteAverage!.toStringAsFixed(1),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    if (show.year.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_today,
                              size: 14, color: theme.hintColor),
                          const SizedBox(width: 4),
                          Text(show.year,
                              style: TextStyle(color: theme.hintColor)),
                        ],
                      ),
                    if (show.seasonsText.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.video_library,
                              size: 14, color: theme.hintColor),
                          const SizedBox(width: 4),
                          Text(show.seasonsText,
                              style: TextStyle(color: theme.hintColor)),
                        ],
                      ),
                    if (show.episodesText.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_circle_outline,
                              size: 14, color: theme.hintColor),
                          const SizedBox(width: 4),
                          Text(show.episodesText,
                              style: TextStyle(color: theme.hintColor)),
                        ],
                      ),
                  ],
                ),

                if (show.status != null && show.status!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(show.status!).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _statusColor(show.status!).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      show.status!,
                      style: TextStyle(
                        fontSize: 12,
                        color: _statusColor(show.status!),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],

                if (show.genres.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: show.genres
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

                if (show.networks.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'On: ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          show.networks.join(', '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                if (show.trailerYoutubeKey != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: NeumorphicButton(
                      onPressed: () {
                        if (_showTrailer) {
                          _stopTrailer();
                        } else {
                          _playTrailer(show.trailerYoutubeKey!);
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

                if (show.overview != null &&
                    show.overview!.isNotEmpty) ...[
                  Text(
                    'Synopsis',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    show.overview!,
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

  Widget _buildBackdrop(ThemeData theme, dynamic show) {
    final imageUrl = show.backdropUrl ?? show.posterUrl;
    if (imageUrl == null) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.tv_rounded, size: 64, color: Colors.grey),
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

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'returning series':
        return Colors.green;
      case 'ended':
        return Colors.grey;
      case 'canceled':
        return Colors.red;
      case 'in production':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
