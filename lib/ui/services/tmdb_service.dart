import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/model/movie_model.dart';
import 'package:template_project/ui/common/model/tv_show_model.dart';
import 'package:template_project/ui/services/environment_service.dart';
import 'package:template_project/ui/services/http_service.dart';
import 'package:template_project/ui/services/logger_service.dart';

class TmdbService {
  static const _baseUrl = 'https://api.themoviedb.org/3';
  HttpService get _http => locator<HttpService>();

  String? get _apiKey {
    final key = EnvironmentService.config.tmdbApiKey;
    if (key.isEmpty) return null;
    return key;
  }

  // ---------------------------------------------------------------------------
  // Movies
  // ---------------------------------------------------------------------------

  Future<List<MovieModel>> searchMovies(String query) async {
    if (_apiKey == null) return _searchMockMovies(query);
    try {
      final uri = Uri.parse('$_baseUrl/search/movie').replace(
        queryParameters: {'api_key': _apiKey!, 'query': query, 'page': '1'},
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService searchMovies failed: $e', tag: 'TMDB');
      return _searchMockMovies(query);
    }
  }

  Future<List<MovieModel>> discoverMovies({
    int? genreId,
    int? year,
    String sortBy = 'popularity.desc',
  }) async {
    if (_apiKey == null) return _getMockMovies(sortBy: sortBy);
    try {
      final params = <String, String>{
        'api_key': _apiKey!,
        'page': '1',
        'sort_by': sortBy,
      };
      if (genreId != null) params['with_genres'] = genreId.toString();
      if (year != null) params['primary_release_year'] = year.toString();
      final uri = Uri.parse('$_baseUrl/discover/movie').replace(
        queryParameters: params,
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService discoverMovies failed: $e',
          tag: 'TMDB');
      return _getMockMovies(sortBy: sortBy);
    }
  }

  Future<List<MovieModel>> getTrendingMovies() async {
    if (_apiKey == null) return _getMockTrending();
    try {
      final uri = Uri.parse('$_baseUrl/trending/movie/day').replace(
        queryParameters: {'api_key': _apiKey!},
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService getTrendingMovies failed: $e',
          tag: 'TMDB');
      return _getMockTrending();
    }
  }

  Future<List<MovieModel>> getTopRatedMovies() async {
    if (_apiKey == null) return _getMockTopRated();
    try {
      final uri = Uri.parse('$_baseUrl/movie/top_rated').replace(
        queryParameters: {'api_key': _apiKey!, 'page': '1'},
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService getTopRatedMovies failed: $e',
          tag: 'TMDB');
      return _getMockTopRated();
    }
  }

  Future<MovieDetailModel?> getMovieDetail(int movieId) async {
    if (_apiKey == null) return _getMockDetail(movieId);
    try {
      final uri = Uri.parse('$_baseUrl/movie/$movieId').replace(
        queryParameters: {'api_key': _apiKey!},
      );
      final movie = await _http.getJson(uri);
      final videosUri = Uri.parse('$_baseUrl/movie/$movieId/videos').replace(
        queryParameters: {'api_key': _apiKey!},
      );
      final videosData = await _http.getJson(videosUri);
      final videos = videosData['results'] as List<dynamic>? ?? [];
      String? trailerKey;
      for (final v in videos) {
        final map = v as Map<String, dynamic>;
        if (map['site'] == 'YouTube' &&
            (map['type'] == 'Trailer' || map['type'] == 'Teaser')) {
          trailerKey = map['key'] as String?;
          if (map['official'] == true) break;
        }
      }
      trailerKey ??= videos.isNotEmpty
          ? (videos.first as Map<String, dynamic>)['key'] as String?
          : null;

      final genreList = (movie['genres'] as List<dynamic>?)
              ?.map((g) => (g as Map<String, dynamic>)['name'] as String? ?? '')
              .where((g) => g.isNotEmpty)
              .toList() ??
          [];

      return MovieDetailModel(
        id: movie['id'] as int? ?? 0,
        title: movie['title'] as String? ?? '',
        overview: movie['overview'] as String?,
        posterPath: movie['poster_path'] as String?,
        backdropPath: movie['backdrop_path'] as String?,
        releaseDate: movie['release_date'] as String?,
        voteAverage: (movie['vote_average'] as num?)?.toDouble(),
        genreIds: [],
        trailerYoutubeKey: trailerKey,
        runtime: movie['runtime'] as int?,
        genres: genreList,
      );
    } catch (e) {
      LoggerService.warning('TmdbService getMovieDetail failed: $e',
          tag: 'TMDB');
      return _getMockDetail(movieId);
    }
  }

  // ---------------------------------------------------------------------------
  // TV Series
  // ---------------------------------------------------------------------------

  Future<List<TvShowModel>> searchSeries(String query) async {
    if (_apiKey == null) return _searchMockSeries(query);
    try {
      final uri = Uri.parse('$_baseUrl/search/tv').replace(
        queryParameters: {'api_key': _apiKey!, 'query': query, 'page': '1'},
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => TvShowModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService searchSeries failed: $e', tag: 'TMDB');
      return _searchMockSeries(query);
    }
  }

  Future<List<TvShowModel>> getTrendingSeries() async {
    if (_apiKey == null) return _getMockTrendingSeries();
    try {
      final uri = Uri.parse('$_baseUrl/trending/tv/day').replace(
        queryParameters: {'api_key': _apiKey!},
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => TvShowModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService getTrendingSeries failed: $e',
          tag: 'TMDB');
      return _getMockTrendingSeries();
    }
  }

  Future<List<TvShowModel>> getTopRatedSeries() async {
    if (_apiKey == null) return _getMockTopRatedSeries();
    try {
      final uri = Uri.parse('$_baseUrl/tv/top_rated').replace(
        queryParameters: {'api_key': _apiKey!, 'page': '1'},
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => TvShowModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService getTopRatedSeries failed: $e',
          tag: 'TMDB');
      return _getMockTopRatedSeries();
    }
  }

  Future<List<TvShowModel>> discoverSeries({
    String sortBy = 'popularity.desc',
  }) async {
    if (_apiKey == null) return _getMockDiscoverSeries();
    try {
      final uri = Uri.parse('$_baseUrl/discover/tv').replace(
        queryParameters: {
          'api_key': _apiKey!,
          'page': '1',
          'sort_by': sortBy,
        },
      );
      final data = await _http.getJson(uri);
      final list = data['results'] as List<dynamic>? ?? [];
      return list
          .map((e) => TvShowModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      LoggerService.warning('TmdbService discoverSeries failed: $e',
          tag: 'TMDB');
      return _getMockDiscoverSeries();
    }
  }

  Future<TvShowDetailModel?> getSeriesDetail(int seriesId) async {
    if (_apiKey == null) return _getMockSeriesDetail(seriesId);
    try {
      final uri = Uri.parse('$_baseUrl/tv/$seriesId').replace(
        queryParameters: {'api_key': _apiKey!},
      );
      final show = await _http.getJson(uri);

      final videosUri = Uri.parse('$_baseUrl/tv/$seriesId/videos').replace(
        queryParameters: {'api_key': _apiKey!},
      );
      final videosData = await _http.getJson(videosUri);
      final videos = videosData['results'] as List<dynamic>? ?? [];
      String? trailerKey;
      for (final v in videos) {
        final map = v as Map<String, dynamic>;
        if (map['site'] == 'YouTube' &&
            (map['type'] == 'Trailer' || map['type'] == 'Teaser')) {
          trailerKey = map['key'] as String?;
          if (map['official'] == true) break;
        }
      }
      trailerKey ??= videos.isNotEmpty
          ? (videos.first as Map<String, dynamic>)['key'] as String?
          : null;

      final genreList = (show['genres'] as List<dynamic>?)
              ?.map((g) => (g as Map<String, dynamic>)['name'] as String? ?? '')
              .where((g) => g.isNotEmpty)
              .toList() ??
          [];

      final networkList = (show['networks'] as List<dynamic>?)
              ?.map(
                  (n) => (n as Map<String, dynamic>)['name'] as String? ?? '')
              .where((n) => n.isNotEmpty)
              .toList() ??
          [];

      return TvShowDetailModel(
        id: show['id'] as int? ?? 0,
        name: show['name'] as String? ?? '',
        overview: show['overview'] as String?,
        posterPath: show['poster_path'] as String?,
        backdropPath: show['backdrop_path'] as String?,
        firstAirDate: show['first_air_date'] as String?,
        voteAverage: (show['vote_average'] as num?)?.toDouble(),
        genreIds: [],
        trailerYoutubeKey: trailerKey,
        numberOfSeasons: show['number_of_seasons'] as int?,
        numberOfEpisodes: show['number_of_episodes'] as int?,
        status: show['status'] as String?,
        genres: genreList,
        networks: networkList,
      );
    } catch (e) {
      LoggerService.warning('TmdbService getSeriesDetail failed: $e',
          tag: 'TMDB');
      return _getMockSeriesDetail(seriesId);
    }
  }

  // ---------------------------------------------------------------------------
  // Mock movie data
  // ---------------------------------------------------------------------------

  static const _mockMovies = [
    MovieModel(
      id: 550,
      title: 'Fight Club',
      overview:
          'A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.',
      posterPath: '/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
      backdropPath: '/hZkgoQYus5dXo3H8T7Uef6DNknx.jpg',
      releaseDate: '1999-10-15',
      voteAverage: 8.4,
      genreIds: [18, 53],
    ),
    MovieModel(
      id: 680,
      title: 'Pulp Fiction',
      overview:
          'The lives of two mob hitmen, a boxer, a gangster and his wife intertwine in four tales of violence and redemption.',
      posterPath: '/d5iIlFn5s0ImszYzBPb8JPIfbXD.jpg',
      backdropPath: '/suaEOtk1N1sgg2MTM7oZd2cfVp3.jpg',
      releaseDate: '1994-09-10',
      voteAverage: 8.5,
      genreIds: [53, 80],
    ),
    MovieModel(
      id: 278,
      title: 'The Shawshank Redemption',
      overview:
          'Imprisoned in the 1940s for the double murder of his wife and her lover, Andy Dufresne begins a new life at Shawshank prison.',
      posterPath: '/9cjIGRQL46z1VgHRKlEz5GCnhCm.jpg',
      backdropPath: '/kXfqcdQKsToO0OUXHcrrNCHDBzO.jpg',
      releaseDate: '1994-09-23',
      voteAverage: 8.7,
      genreIds: [18, 80],
    ),
    MovieModel(
      id: 155,
      title: 'The Dark Knight',
      overview:
          'Batman raises the stakes in his war on crime. With the help of Lt. Jim Gordon and District Attorney Harvey Dent, Batman sets out to dismantle the remaining criminal organizations.',
      posterPath: '/qJ2tW6WMUDux911BTUgMe1VYRuk.jpg',
      backdropPath: '/nMKdUUepR0i5zn0y1T4CsSB5ez.jpg',
      releaseDate: '2008-07-16',
      voteAverage: 8.5,
      genreIds: [28, 80, 18],
    ),
    MovieModel(
      id: 238,
      title: 'The Godfather',
      overview:
          'Spanning the years 1945 to 1955, a chronicle of the fictional Italian-American Corleone crime family.',
      posterPath: '/3bhkrj58Vtu7enYsRolD1fZdja1.jpg',
      backdropPath: '/tmU7GeKVybMWFButWEGl2M4GeiP.jpg',
      releaseDate: '1972-03-14',
      voteAverage: 8.7,
      genreIds: [18, 80],
    ),
    MovieModel(
      id: 497,
      title: 'The Green Mile',
      overview:
          'A supernatural tale set on death row in a Southern prison, where gentle giant John Coffey possesses the mysterious power to heal.',
      posterPath: '/velWPhVMQeQKcxggNEU8YmIo52R.jpg',
      backdropPath: '/l6hQWH9eDksNJNiXWYRkWqikOdu.jpg',
      releaseDate: '1999-12-10',
      voteAverage: 8.5,
      genreIds: [14, 18, 80],
    ),
    MovieModel(
      id: 13,
      title: 'Forrest Gump',
      overview:
          'A man with a low IQ has accomplished great things in his life and been present during significant historic events.',
      posterPath: '/arw2vcBveWOVZr6pxd9XTd1TdQa.jpg',
      backdropPath: '/7c9UVPPiTPltouxRVY6N9uugaVA.jpg',
      releaseDate: '1994-07-06',
      voteAverage: 8.5,
      genreIds: [35, 18, 10749],
    ),
    MovieModel(
      id: 603,
      title: 'The Matrix',
      overview:
          'Set in the 22nd century, The Matrix tells the story of a computer hacker who joins a group of underground insurgents fighting the vast and powerful computers who now rule the earth.',
      posterPath: '/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg',
      backdropPath: '/fNG7i7RqMErkcqhohV2a6cV1Ehy.jpg',
      releaseDate: '1999-03-30',
      voteAverage: 8.2,
      genreIds: [28, 878],
    ),
    MovieModel(
      id: 157336,
      title: 'Interstellar',
      overview:
          'The adventures of a group of explorers who make use of a newly discovered wormhole to surpass the limitations on human space travel.',
      posterPath: '/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
      backdropPath: '/xJHokMbljvjADYdit5fK1B4FmLG.jpg',
      releaseDate: '2014-11-05',
      voteAverage: 8.4,
      genreIds: [12, 18, 878],
    ),
    MovieModel(
      id: 120,
      title: 'The Lord of the Rings: The Fellowship of the Ring',
      overview:
          'Young hobbit Frodo Baggins, after inheriting a mysterious ring from his uncle Bilbo, must leave his home in order to keep it from falling into the hands of its evil creator.',
      posterPath: '/6oom5QYQ2yQTMJIbnvbkBL9cHo6.jpg',
      backdropPath: '/pIUvQ9Ed35wlWhY2oU6OmwEgzx8.jpg',
      releaseDate: '2001-12-18',
      voteAverage: 8.4,
      genreIds: [12, 14, 28],
    ),
    MovieModel(
      id: 244786,
      title: 'Whiplash',
      overview:
          'Under the direction of a ruthless instructor, a talented young drummer begins to pursue perfection at any cost.',
      posterPath: '/7fn624j5lj3xTme2SgiLCeuedmO.jpg',
      backdropPath: '/fRGxZuo7jJUWQsVzHmGVnASQynT.jpg',
      releaseDate: '2014-10-10',
      voteAverage: 8.4,
      genreIds: [18, 10402],
    ),
    MovieModel(
      id: 424,
      title: "Schindler's List",
      overview:
          'The true story of how businessman Oskar Schindler saved over a thousand Jewish lives from the Nazis while they worked as slaves in his factory.',
      posterPath: '/sF1U4EUQS8YHUYjNl3pMGNIQyr0.jpg',
      backdropPath: '/loRmRzQXZeqG78TqZuoKcPjLXyJ.jpg',
      releaseDate: '1993-12-15',
      voteAverage: 8.6,
      genreIds: [18, 36, 10752],
    ),
    MovieModel(
      id: 568124,
      title: 'Encanto',
      overview:
          'The tale of an extraordinary family, the Madrigals, who live hidden in the mountains of Colombia, in a magical house.',
      posterPath: '/4j0PNHkMr5ax3IA8tjtxcmPU3QT.jpg',
      backdropPath: '/3G1Q5xF40HkUBJXxt2DQgQzKTp5.jpg',
      releaseDate: '2021-11-24',
      voteAverage: 7.2,
      genreIds: [16, 35, 10751, 14],
    ),
    MovieModel(
      id: 438631,
      title: 'Dune',
      overview:
          'Paul Atreides, a brilliant and gifted young man born into a great destiny beyond his understanding, must travel to the most dangerous planet in the universe.',
      posterPath: '/d5NXSklXo0qyIYkgV94XAgMIckC.jpg',
      backdropPath: '/jYEW5xZkZk2WTrdbMGAPFuBqbDc.jpg',
      releaseDate: '2021-09-15',
      voteAverage: 7.8,
      genreIds: [878, 12],
    ),
    MovieModel(
      id: 872585,
      title: 'Oppenheimer',
      overview:
          'The story of J. Robert Oppenheimer\'s role in the development of the atomic bomb during World War II.',
      posterPath: '/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
      backdropPath: '/fm6KqXpk3M2HVveHwCrBSSBaO0V.jpg',
      releaseDate: '2023-07-19',
      voteAverage: 8.1,
      genreIds: [18, 36],
    ),
    MovieModel(
      id: 939243,
      title: 'Sonic the Hedgehog 3',
      overview:
          'Sonic, Knuckles, and Tails reunite against a powerful new adversary, Shadow, a mysterious villain with powers unlike anything they have faced before.',
      posterPath: '/d8Ryb8AunYAuycVKDp5HpdWPKgC.jpg',
      releaseDate: '2024-12-19',
      voteAverage: 7.6,
      genreIds: [28, 878, 35, 10751],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Mock series data
  // ---------------------------------------------------------------------------

  static const _mockSeries = [
    TvShowModel(
      id: 1396,
      name: 'Breaking Bad',
      overview:
          'A chemistry teacher diagnosed with inoperable lung cancer turns to manufacturing and selling methamphetamine with a former student.',
      posterPath: '/ggFHVNu6YYI5L9pCfOacjizRGt.jpg',
      backdropPath: '/tsRy63Mu5cu8etL1X7ZLyf7UP1M.jpg',
      firstAirDate: '2008-01-20',
      voteAverage: 8.9,
      genreIds: [18, 80],
    ),
    TvShowModel(
      id: 1399,
      name: 'Game of Thrones',
      overview:
          'Seven noble families fight for control of the mythical land of Westeros. Friction between the houses leads to full-scale war.',
      posterPath: '/1XS1oqL89opfnbLl8WnZY1O1uJx.jpg',
      backdropPath: '/suopoADq0k8YZr4dQXcU6pToj6s.jpg',
      firstAirDate: '2011-04-17',
      voteAverage: 8.4,
      genreIds: [10765, 18, 10759],
    ),
    TvShowModel(
      id: 66732,
      name: 'Stranger Things',
      overview:
          'When a young boy vanishes, a small town uncovers a mystery involving secret experiments, terrifying supernatural forces, and one strange little girl.',
      posterPath: '/49WJfeN0moxb9IPfGn8AIqMGskD.jpg',
      backdropPath: '/56v2KjBlYj4sSNHL8GFDXOjJdnQ.jpg',
      firstAirDate: '2016-07-15',
      voteAverage: 8.6,
      genreIds: [18, 10765, 9648],
    ),
    TvShowModel(
      id: 100088,
      name: 'The Last of Us',
      overview:
          'Twenty years after modern civilization has been destroyed, Joel, a hardened survivor, is hired to smuggle Ellie out of an oppressive quarantine zone.',
      posterPath: '/uKvVjHNqB5VmOrdxqAt2F7J78ED.jpg',
      backdropPath: '/uDgy6hyPd82kOHh6I95FLtLnj6p.jpg',
      firstAirDate: '2023-01-15',
      voteAverage: 8.8,
      genreIds: [18, 10765, 10759],
    ),
    TvShowModel(
      id: 94997,
      name: 'House of the Dragon',
      overview:
          'The Targaryen dynasty is at the absolute apex of its power, with more than 15 dragons under their yoke. Most combative combatants the world has ever seen.',
      posterPath: '/z2yahl2uefxDCl0nogcRBstwruJ.jpg',
      backdropPath: '/etj8E2o0Bud0HkONVQPjyCkIvpv.jpg',
      firstAirDate: '2022-08-21',
      voteAverage: 8.4,
      genreIds: [10765, 18, 10759],
    ),
    TvShowModel(
      id: 1418,
      name: 'The Big Bang Theory',
      overview:
          'The sitcom is centered on five characters living in Pasadena, California: roommates Leonard Hofstadter and Sheldon Cooper.',
      posterPath: '/oohvlirRnOgFUiYF9sBN4srSnv9.jpg',
      backdropPath: '/nGsNruW3W27V6r4gkyc3iiEGsKR.jpg',
      firstAirDate: '2007-09-24',
      voteAverage: 7.9,
      genreIds: [35],
    ),
    TvShowModel(
      id: 63174,
      name: 'Lucifer',
      overview:
          'Bored and unhappy as the Lord of Hell, Lucifer Morningstar abandoned his throne and retired to Los Angeles, where he has teamed up with LAPD detective Chloe Decker.',
      posterPath: '/4EYPN5mVIhKLfxGruy7Dy41dTVn.jpg',
      backdropPath: '/ta5oblpMlEcIPIS2YGcq9XEkWK2.jpg',
      firstAirDate: '2016-01-25',
      voteAverage: 8.5,
      genreIds: [80, 10765],
    ),
    TvShowModel(
      id: 456,
      name: 'The Simpsons',
      overview:
          'Set in Springfield, the average American city, the show focuses on the antics and everyday adventures of the Simpson family.',
      posterPath: '/tubgEpjTUA7t0kejVMBsNBZDarZ.jpg',
      backdropPath: '/adZ9ldSlkGfLfsHNbh37ZThCcgU.jpg',
      firstAirDate: '1989-12-17',
      voteAverage: 8.0,
      genreIds: [16, 35, 10751],
    ),
    TvShowModel(
      id: 60574,
      name: 'Peaky Blinders',
      overview:
          'A gangster family epic set in 1919 Birmingham, England about a gang who sew razor blades in the peaks of their caps.',
      posterPath: '/vUUqzWa2LnHIVqkaKVlVGkVcZIW.jpg',
      backdropPath: '/wiE9doxiLwq3WCGamDIOb2PqBqc.jpg',
      firstAirDate: '2013-09-12',
      voteAverage: 8.5,
      genreIds: [18, 80],
    ),
    TvShowModel(
      id: 93405,
      name: 'Squid Game',
      overview:
          'Hundreds of cash-strapped players accept a strange invitation to compete in children\'s games. Inside, a tempting prize awaits — with deadly high stakes.',
      posterPath: '/dDlEmu3EZ0Pgg93K2SVNLCjCSvE.jpg',
      backdropPath: '/oaGvjB0DvdhXhOAuADfHb261ZHa.jpg',
      firstAirDate: '2021-09-17',
      voteAverage: 7.8,
      genreIds: [10759, 9648, 18],
    ),
    TvShowModel(
      id: 71912,
      name: 'The Witcher',
      overview:
          'Geralt of Rivia, a mutated monster-hunter for hire, journeys toward his destiny in a turbulent world.',
      posterPath: '/7vjaCdMw15FEbXyLQTVa04URsPm.jpg',
      backdropPath: '/jBJWaqoSCiARWtfV0GlqHrcdiJq.jpg',
      firstAirDate: '2019-12-20',
      voteAverage: 8.1,
      genreIds: [10765, 18, 10759],
    ),
    TvShowModel(
      id: 84958,
      name: 'Loki',
      overview:
          'After stealing the Tesseract during the events of "Avengers: Endgame," an alternate version of Loki is brought to the mysterious Time Variance Authority.',
      posterPath: '/voHUmluYmKyleFkTu3lOXQG702u.jpg',
      backdropPath: '/q3jHCb4dMfYF6ojAbwQiIpFjdx1.jpg',
      firstAirDate: '2021-06-09',
      voteAverage: 8.2,
      genreIds: [18, 10765, 10759],
    ),
    TvShowModel(
      id: 1429,
      name: 'Attack on Titan',
      overview:
          'Several hundred years ago, humans were nearly exterminated by Titans. A young boy named Eren Yeager vows to cleanse the earth of the giant humanoid Titans.',
      posterPath: '/hTP1DtLGFamjfu8WqjnuQdP1n4i.jpg',
      backdropPath: '/sHim6U0ANsbzxcmNAOUUSqMnRKP.jpg',
      firstAirDate: '2013-04-07',
      voteAverage: 8.7,
      genreIds: [16, 10765, 10759],
    ),
    TvShowModel(
      id: 246,
      name: 'Avatar: The Last Airbender',
      overview:
          'In a war-torn world of elemental magic, a young boy reawakens to undertake a dangerous mystic quest to fulfill his destiny as the Avatar.',
      posterPath: '/cHFZA0aKlGBqkxkjVsHRT8hFEbx.jpg',
      backdropPath: '/gn3PzkcdE9JRbMhPfnJgpKqfLLD.jpg',
      firstAirDate: '2005-02-21',
      voteAverage: 8.7,
      genreIds: [16, 10759, 10765],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Mock movie helpers
  // ---------------------------------------------------------------------------

  List<MovieModel> _getMockMovies({String? sortBy}) {
    final movies = List<MovieModel>.from(_mockMovies);
    if (sortBy == 'vote_average.desc') {
      movies.sort(
          (a, b) => (b.voteAverage ?? 0).compareTo(a.voteAverage ?? 0));
    } else if (sortBy == 'release_date.desc') {
      movies.sort(
          (a, b) => (b.releaseDate ?? '').compareTo(a.releaseDate ?? ''));
    }
    return movies;
  }

  List<MovieModel> _searchMockMovies(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _mockMovies;
    return _mockMovies
        .where((m) => m.title.toLowerCase().contains(q))
        .toList();
  }

  List<MovieModel> _getMockTrending() => _mockMovies.sublist(0, 8);

  List<MovieModel> _getMockTopRated() {
    final sorted = List<MovieModel>.from(_mockMovies);
    sorted.sort(
        (a, b) => (b.voteAverage ?? 0).compareTo(a.voteAverage ?? 0));
    return sorted.sublist(0, 8);
  }

  MovieDetailModel _getMockDetail(int movieId) {
    final base = _mockMovies.firstWhere(
      (m) => m.id == movieId,
      orElse: () => _mockMovies.first,
    );

    const trailerKeys = {
      550: 'SUXWAEX2jlg',
      680: 's7EdQ4FqbhY',
      278: '6hB3S9bIaco',
      155: 'EXeTwQWrcwY',
      238: 'sY1S34973zA',
      603: 'vKQi3bBA1y8',
      157336: 'zSWdZVtXT7E',
      120: 'V75dMMIW2B4',
      872585: 'uYPbbksJxIg',
      438631: '8g18jFHCLXk',
    };

    const runtimes = {
      550: 139,
      680: 154,
      278: 142,
      155: 152,
      238: 175,
      603: 136,
      157336: 169,
      120: 178,
      872585: 181,
      438631: 155,
    };

    return MovieDetailModel(
      id: base.id,
      title: base.title,
      overview: base.overview,
      posterPath: base.posterPath,
      backdropPath: base.backdropPath,
      releaseDate: base.releaseDate,
      voteAverage: base.voteAverage,
      genreIds: base.genreIds,
      trailerYoutubeKey: trailerKeys[base.id],
      runtime: runtimes[base.id] ?? 120,
      genres: base.genreIds
          .map((id) => genreNames[id])
          .whereType<String>()
          .toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Mock series helpers
  // ---------------------------------------------------------------------------

  List<TvShowModel> _searchMockSeries(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _mockSeries;
    return _mockSeries
        .where((s) => s.name.toLowerCase().contains(q))
        .toList();
  }

  List<TvShowModel> _getMockTrendingSeries() => _mockSeries.sublist(0, 8);

  List<TvShowModel> _getMockTopRatedSeries() {
    final sorted = List<TvShowModel>.from(_mockSeries);
    sorted.sort(
        (a, b) => (b.voteAverage ?? 0).compareTo(a.voteAverage ?? 0));
    return sorted.sublist(0, 8);
  }

  List<TvShowModel> _getMockDiscoverSeries() {
    return _mockSeries;
  }

  TvShowDetailModel _getMockSeriesDetail(int seriesId) {
    final base = _mockSeries.firstWhere(
      (s) => s.id == seriesId,
      orElse: () => _mockSeries.first,
    );

    const trailerKeys = {
      1396: 'HhesaQXLuRY', // Breaking Bad
      1399: 'KPLWWIOCOOQ', // Game of Thrones
      66732: 'b9EkMc79ZSU', // Stranger Things
      100088: 'uLtkt8BonwM', // The Last of Us
      94997: 'DotnJ7tTA34', // House of the Dragon
      93405: 'oqxAJKy0ii4', // Squid Game
      71912: 'ndl1W4ltcJo', // The Witcher
    };

    const seasons = {
      1396: 5,
      1399: 8,
      66732: 4,
      100088: 2,
      94997: 2,
      1418: 12,
      63174: 6,
      456: 35,
      60574: 6,
      93405: 2,
      71912: 3,
      84958: 2,
      1429: 4,
      246: 3,
    };

    const episodes = {
      1396: 62,
      1399: 73,
      66732: 34,
      100088: 12,
      94997: 18,
      1418: 279,
      63174: 93,
      456: 750,
      60574: 36,
      93405: 16,
      71912: 24,
      84958: 12,
      1429: 87,
      246: 61,
    };

    return TvShowDetailModel(
      id: base.id,
      name: base.name,
      overview: base.overview,
      posterPath: base.posterPath,
      backdropPath: base.backdropPath,
      firstAirDate: base.firstAirDate,
      voteAverage: base.voteAverage,
      genreIds: base.genreIds,
      trailerYoutubeKey: trailerKeys[base.id],
      numberOfSeasons: seasons[base.id] ?? 1,
      numberOfEpisodes: episodes[base.id] ?? 10,
      genres: base.genreIds
          .map((id) => tvGenreNames[id])
          .whereType<String>()
          .toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // Genre maps
  // ---------------------------------------------------------------------------

  static const genreNames = {
    28: 'Action',
    12: 'Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    14: 'Fantasy',
    36: 'History',
    27: 'Horror',
    10402: 'Music',
    9648: 'Mystery',
    10749: 'Romance',
    878: 'Sci-Fi',
    53: 'Thriller',
    10752: 'War',
    37: 'Western',
  };

  static const tvGenreNames = {
    10759: 'Action & Adventure',
    16: 'Animation',
    35: 'Comedy',
    80: 'Crime',
    99: 'Documentary',
    18: 'Drama',
    10751: 'Family',
    10762: 'Kids',
    9648: 'Mystery',
    10763: 'News',
    10764: 'Reality',
    10765: 'Sci-Fi & Fantasy',
    10766: 'Soap',
    10767: 'Talk',
    10768: 'War & Politics',
    37: 'Western',
  };
}
