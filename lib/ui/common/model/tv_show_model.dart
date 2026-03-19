class TvShowModel {
  final int id;
  final String name;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final String? firstAirDate;
  final double? voteAverage;
  final List<int> genreIds;

  const TvShowModel({
    required this.id,
    required this.name,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.firstAirDate,
    this.voteAverage,
    this.genreIds = const [],
  });

  String? get posterUrl {
    if (posterPath == null || posterPath!.isEmpty) return null;
    if (posterPath!.startsWith('http')) return posterPath;
    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  String? get backdropUrl {
    if (backdropPath == null || backdropPath!.isEmpty) return null;
    if (backdropPath!.startsWith('http')) return backdropPath;
    return 'https://image.tmdb.org/t/p/w780$backdropPath';
  }

  String get year {
    if (firstAirDate == null || firstAirDate!.length < 4) return '';
    return firstAirDate!.substring(0, 4);
  }

  factory TvShowModel.fromJson(Map<String, dynamic> json) {
    return TvShowModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? json['title'] as String? ?? '',
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      firstAirDate: json['first_air_date'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      genreIds: (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => (e is int) ? e : int.tryParse(e.toString()) ?? 0)
              .whereType<int>()
              .toList() ??
          [],
    );
  }
}

class TvShowDetailModel extends TvShowModel {
  final String? trailerYoutubeKey;
  final int? numberOfSeasons;
  final int? numberOfEpisodes;
  final String? status;
  final List<String> genres;
  final List<String> networks;

  const TvShowDetailModel({
    required super.id,
    required super.name,
    super.overview,
    super.posterPath,
    super.backdropPath,
    super.firstAirDate,
    super.voteAverage,
    super.genreIds,
    this.trailerYoutubeKey,
    this.numberOfSeasons,
    this.numberOfEpisodes,
    this.status,
    this.genres = const [],
    this.networks = const [],
  });

  String? get trailerUrl {
    if (trailerYoutubeKey == null || trailerYoutubeKey!.isEmpty) return null;
    return 'https://www.youtube.com/watch?v=$trailerYoutubeKey';
  }

  String get seasonsText {
    if (numberOfSeasons == null) return '';
    return '$numberOfSeasons Season${numberOfSeasons == 1 ? '' : 's'}';
  }

  String get episodesText {
    if (numberOfEpisodes == null) return '';
    return '$numberOfEpisodes Episodes';
  }
}
