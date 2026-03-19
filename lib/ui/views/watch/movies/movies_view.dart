import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/skeleton_loader.dart';
import 'package:template_project/ui/common/model/movie_model.dart';
import 'package:template_project/ui/common/model/tv_show_model.dart';
import 'package:template_project/ui/views/watch/movies/movie_detail_sheet.dart';
import 'package:template_project/ui/views/watch/movies/series_detail_sheet.dart';
import 'package:template_project/ui/views/watch/movies/movies_viewmodel.dart';

class MoviesView extends StackedView<MoviesViewModel> {
  const MoviesView({super.key});

  @override
  Widget builder(
      BuildContext context, MoviesViewModel viewModel, Widget? child) {
    final neuTheme = NeumorphicTheme.currentTheme(context);
    final theme = Theme.of(context);

    if (viewModel.isLoading &&
        viewModel.trending.isEmpty &&
        viewModel.trendingSeries.isEmpty) {
      return _buildLoadingSkeleton(theme);
    }

    return RefreshIndicator(
      onRefresh: viewModel.refreshAll,
      child: Column(
        children: [
          // Movies / Series toggle
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Row(
              children: [
                _ToggleChip(
                  label: 'Movies',
                  selected: !viewModel.showSeries,
                  onTap: () => viewModel.toggleContentMode(false),
                ),
                const SizedBox(width: 8),
                _ToggleChip(
                  label: 'Series',
                  selected: viewModel.showSeries,
                  onTap: () => viewModel.toggleContentMode(true),
                ),
              ],
            ),
          ),
          // Search bar
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Neumorphic(
              style: NeumorphicStyle(
                depth: -2,
                intensity: 0.7,
                boxShape:
                    NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
              ),
              child: TextField(
                onChanged: viewModel.setSearchQuery,
                onSubmitted: (_) => viewModel.onSearchSubmitted(),
                decoration: InputDecoration(
                  hintText: viewModel.showSeries
                      ? 'Search series...'
                      : 'Search movies...',
                  hintStyle: TextStyle(color: theme.hintColor),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: theme.colorScheme.primary),
                  suffixIcon: viewModel.isSearching
                      ? IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: viewModel.clearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          Expanded(
            child: viewModel.showSeries
                ? _buildSeriesContent(context, viewModel, theme, neuTheme)
                : _buildMoviesContent(context, viewModel, theme, neuTheme),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Movies content
  // ---------------------------------------------------------------------------

  Widget _buildMoviesContent(BuildContext context, MoviesViewModel viewModel,
      ThemeData theme, NeumorphicThemeData neuTheme) {
    if (viewModel.isSearching) {
      return _buildMovieSearchResults(context, viewModel, theme);
    }
    return _buildMovieBrowse(context, viewModel, theme);
  }

  Widget _buildMovieSearchResults(
      BuildContext context, MoviesViewModel viewModel, ThemeData theme) {
    if (viewModel.searchResults.isEmpty && !viewModel.isLoading) {
      return _buildEmptyState(theme, Icons.search_off, 'No results found');
    }

    return GridView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.55,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: viewModel.searchResults.length,
      itemBuilder: (context, index) {
        final movie = viewModel.searchResults[index];
        return _MoviePosterCard(
          posterUrl: movie.posterUrl,
          title: movie.title,
          voteAverage: movie.voteAverage,
          year: movie.year,
          onTap: () => _openMovieDetail(context, viewModel, movie),
        );
      },
    );
  }

  Widget _buildMovieBrowse(
      BuildContext context, MoviesViewModel viewModel, ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (viewModel.trending.isNotEmpty) ...[
          _SectionHeader(title: 'Trending Now', theme: theme),
          _HorizontalPosterRow(
            items: viewModel.trending,
            onTap: (movie) => _openMovieDetail(context, viewModel, movie),
          ),
        ],
        if (viewModel.topRated.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionHeader(title: 'Top Rated', theme: theme),
          _HorizontalPosterRow(
            items: viewModel.topRated,
            onTap: (movie) => _openMovieDetail(context, viewModel, movie),
          ),
        ],
        if (viewModel.discover.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionHeader(title: 'Discover', theme: theme),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.55,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: viewModel.discover.length,
            itemBuilder: (context, index) {
              final movie = viewModel.discover[index];
              return _MoviePosterCard(
                posterUrl: movie.posterUrl,
                title: movie.title,
                voteAverage: movie.voteAverage,
                year: movie.year,
                onTap: () => _openMovieDetail(context, viewModel, movie),
              );
            },
          ),
        ],
      ],
    );
  }

  void _openMovieDetail(
      BuildContext context, MoviesViewModel viewModel, MovieModel movie) {
    viewModel.selectMovie(movie);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ViewModelBuilder<MoviesViewModel>.nonReactive(
        viewModelBuilder: () => viewModel,
        disposeViewModel: false,
        builder: (context, vm, _) => MovieDetailSheet(viewModel: vm),
      ),
    ).then((_) => viewModel.clearSelectedMovie());
  }

  // ---------------------------------------------------------------------------
  // Series content
  // ---------------------------------------------------------------------------

  Widget _buildSeriesContent(BuildContext context, MoviesViewModel viewModel,
      ThemeData theme, NeumorphicThemeData neuTheme) {
    if (viewModel.isSearching) {
      return _buildSeriesSearchResults(context, viewModel, theme);
    }
    return _buildSeriesBrowse(context, viewModel, theme);
  }

  Widget _buildSeriesSearchResults(
      BuildContext context, MoviesViewModel viewModel, ThemeData theme) {
    if (viewModel.seriesSearchResults.isEmpty && !viewModel.isLoading) {
      return _buildEmptyState(theme, Icons.search_off, 'No results found');
    }

    return GridView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.55,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: viewModel.seriesSearchResults.length,
      itemBuilder: (context, index) {
        final show = viewModel.seriesSearchResults[index];
        return _MoviePosterCard(
          posterUrl: show.posterUrl,
          title: show.name,
          voteAverage: show.voteAverage,
          year: show.year,
          onTap: () => _openSeriesDetail(context, viewModel, show),
        );
      },
    );
  }

  Widget _buildSeriesBrowse(
      BuildContext context, MoviesViewModel viewModel, ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (viewModel.trendingSeries.isNotEmpty) ...[
          _SectionHeader(title: 'Trending Now', theme: theme),
          _HorizontalSeriesRow(
            items: viewModel.trendingSeries,
            onTap: (show) => _openSeriesDetail(context, viewModel, show),
          ),
        ],
        if (viewModel.topRatedSeries.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionHeader(title: 'Top Rated', theme: theme),
          _HorizontalSeriesRow(
            items: viewModel.topRatedSeries,
            onTap: (show) => _openSeriesDetail(context, viewModel, show),
          ),
        ],
        if (viewModel.discoverSeries.isNotEmpty) ...[
          const SizedBox(height: 20),
          _SectionHeader(title: 'Discover', theme: theme),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.55,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: viewModel.discoverSeries.length,
            itemBuilder: (context, index) {
              final show = viewModel.discoverSeries[index];
              return _MoviePosterCard(
                posterUrl: show.posterUrl,
                title: show.name,
                voteAverage: show.voteAverage,
                year: show.year,
                onTap: () => _openSeriesDetail(context, viewModel, show),
              );
            },
          ),
        ],
      ],
    );
  }

  void _openSeriesDetail(
      BuildContext context, MoviesViewModel viewModel, TvShowModel show) {
    viewModel.selectSeries(show);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ViewModelBuilder<MoviesViewModel>.nonReactive(
        viewModelBuilder: () => viewModel,
        disposeViewModel: false,
        builder: (context, vm, _) => SeriesDetailSheet(viewModel: vm),
      ),
    ).then((_) => viewModel.clearSelectedSeries());
  }

  // ---------------------------------------------------------------------------
  // Shared helpers
  // ---------------------------------------------------------------------------

  Widget _buildEmptyState(ThemeData theme, IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: theme.hintColor),
          const SizedBox(height: 12),
          Text(message,
              style: TextStyle(color: theme.hintColor, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.only(top: 16),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: SkeletonLine(
            width: 140,
            height: 20,
            borderRadius: 8,
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (_, __) => const Padding(
              padding: EdgeInsets.only(right: 12),
              child: SkeletonCard(height: 200),
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: SkeletonLine(
            width: 120,
            height: 20,
            borderRadius: 8,
          ),
        ),
        const SkeletonGridLoader(
          itemCount: 6,
          crossAxisCount: 3,
          childAspectRatio: 0.55,
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }

  @override
  MoviesViewModel viewModelBuilder(BuildContext context) => MoviesViewModel();

  @override
  void onViewModelReady(MoviesViewModel viewModel) => viewModel.initialise();
}

// =============================================================================
// Shared widgets
// =============================================================================

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: selected ? -3 : 3,
          intensity: 0.6,
          boxShape:
              NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? theme.colorScheme.primary : theme.hintColor,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final ThemeData theme;

  const _SectionHeader({required this.title, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HorizontalPosterRow extends StatelessWidget {
  final List<MovieModel> items;
  final void Function(MovieModel) onTap;

  const _HorizontalPosterRow({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final movie = items[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 130,
              child: _MoviePosterCard(
                posterUrl: movie.posterUrl,
                title: movie.title,
                voteAverage: movie.voteAverage,
                year: movie.year,
                onTap: () => onTap(movie),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HorizontalSeriesRow extends StatelessWidget {
  final List<TvShowModel> items;
  final void Function(TvShowModel) onTap;

  const _HorizontalSeriesRow({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final show = items[index];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 130,
              child: _MoviePosterCard(
                posterUrl: show.posterUrl,
                title: show.name,
                voteAverage: show.voteAverage,
                year: show.year,
                onTap: () => onTap(show),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MoviePosterCard extends StatelessWidget {
  final String? posterUrl;
  final String title;
  final double? voteAverage;
  final String year;
  final VoidCallback onTap;

  const _MoviePosterCard({
    required this.posterUrl,
    required this.title,
    required this.voteAverage,
    required this.year,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: 3,
          intensity: 0.5,
          boxShape:
              NeumorphicBoxShape.roundRect(BorderRadius.circular(10)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: posterUrl != null
                    ? CachedNetworkImage(
                        imageUrl: posterUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.3),
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) =>
                            _posterPlaceholder(theme),
                      )
                    : _posterPlaceholder(theme),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          if (voteAverage != null) ...[
                            Icon(Icons.star_rounded,
                                size: 12, color: Colors.amber.shade700),
                            const SizedBox(width: 2),
                            Text(
                              voteAverage!.toStringAsFixed(1),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(fontSize: 10),
                            ),
                          ],
                          const Spacer(),
                          if (year.isNotEmpty)
                            Text(
                              year,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                                color: theme.hintColor,
                              ),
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
      ),
    );
  }

  Widget _posterPlaceholder(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      child: const Center(
        child: Icon(Icons.movie_rounded, size: 36, color: Colors.grey),
      ),
    );
  }
}
