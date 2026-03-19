import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/model/movie_model.dart';
import 'package:template_project/ui/common/model/tv_show_model.dart';
import 'package:template_project/ui/services/tmdb_service.dart';

class MoviesViewModel extends AppBaseViewModel {
  final _tmdb = locator<TmdbService>();

  // -- Content mode toggle --
  bool _showSeries = false;
  bool get showSeries => _showSeries;

  void toggleContentMode(bool series) {
    _showSeries = series;
    rebuildUi();
    if (series && _trendingSeries.isEmpty) {
      _loadAllSeries();
    }
  }

  // -- Movies --
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<MovieModel> _trending = [];
  List<MovieModel> get trending => _trending;

  List<MovieModel> _topRated = [];
  List<MovieModel> get topRated => _topRated;

  List<MovieModel> _discover = [];
  List<MovieModel> get discover => _discover;

  List<MovieModel> _searchResults = [];
  List<MovieModel> get searchResults => _searchResults;

  bool get isSearching => _searchQuery.trim().isNotEmpty;

  MovieDetailModel? _selectedMovie;
  MovieDetailModel? get selectedMovie => _selectedMovie;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isDetailLoading = false;
  bool get isDetailLoading => _isDetailLoading;

  // -- Series --
  List<TvShowModel> _trendingSeries = [];
  List<TvShowModel> get trendingSeries => _trendingSeries;

  List<TvShowModel> _topRatedSeries = [];
  List<TvShowModel> get topRatedSeries => _topRatedSeries;

  List<TvShowModel> _discoverSeries = [];
  List<TvShowModel> get discoverSeries => _discoverSeries;

  List<TvShowModel> _seriesSearchResults = [];
  List<TvShowModel> get seriesSearchResults => _seriesSearchResults;

  TvShowDetailModel? _selectedSeries;
  TvShowDetailModel? get selectedSeries => _selectedSeries;

  Future<void> initialise() async {
    _isLoading = true;
    rebuildUi();

    try {
      final results = await Future.wait([
        _tmdb.getTrendingMovies(),
        _tmdb.getTopRatedMovies(),
        _tmdb.discoverMovies(),
      ]);
      _trending = results[0];
      _topRated = results[1];
      _discover = results[2];
    } catch (_) {}

    _isLoading = false;
    rebuildUi();
  }

  Future<void> _loadAllSeries() async {
    _isLoading = true;
    rebuildUi();

    try {
      final results = await Future.wait([
        _tmdb.getTrendingSeries(),
        _tmdb.getTopRatedSeries(),
        _tmdb.discoverSeries(),
      ]);
      _trendingSeries = results[0];
      _topRatedSeries = results[1];
      _discoverSeries = results[2];
    } catch (_) {}

    _isLoading = false;
    rebuildUi();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    rebuildUi();
  }

  Future<void> onSearchSubmitted() async {
    if (_searchQuery.trim().isEmpty) {
      _searchResults = [];
      _seriesSearchResults = [];
      rebuildUi();
      return;
    }
    _isLoading = true;
    rebuildUi();

    try {
      if (_showSeries) {
        _seriesSearchResults =
            await _tmdb.searchSeries(_searchQuery.trim());
      } else {
        _searchResults = await _tmdb.searchMovies(_searchQuery.trim());
      }
    } catch (_) {}

    _isLoading = false;
    rebuildUi();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _seriesSearchResults = [];
    rebuildUi();
  }

  Future<void> selectMovie(MovieModel movie) async {
    _isDetailLoading = true;
    _selectedMovie = null;
    rebuildUi();

    try {
      _selectedMovie = await _tmdb.getMovieDetail(movie.id);
    } catch (_) {}
    _isDetailLoading = false;
    rebuildUi();
  }

  Future<void> selectSeries(TvShowModel show) async {
    _isDetailLoading = true;
    _selectedSeries = null;
    rebuildUi();

    try {
      _selectedSeries = await _tmdb.getSeriesDetail(show.id);
    } catch (_) {}
    _isDetailLoading = false;
    rebuildUi();
  }

  void clearSelectedMovie() {
    _selectedMovie = null;
    rebuildUi();
  }

  void clearSelectedSeries() {
    _selectedSeries = null;
    rebuildUi();
  }

  Future<void> refreshAll() async {
    _isLoading = true;
    rebuildUi();

    try {
      if (_showSeries) {
        final results = await Future.wait([
          _tmdb.getTrendingSeries(),
          _tmdb.getTopRatedSeries(),
          _tmdb.discoverSeries(),
        ]);
        _trendingSeries = results[0];
        _topRatedSeries = results[1];
        _discoverSeries = results[2];
      } else {
        final results = await Future.wait([
          _tmdb.getTrendingMovies(),
          _tmdb.getTopRatedMovies(),
          _tmdb.discoverMovies(),
        ]);
        _trending = results[0];
        _topRated = results[1];
        _discover = results[2];
      }
    } catch (_) {}

    _isLoading = false;
    rebuildUi();
  }
}
