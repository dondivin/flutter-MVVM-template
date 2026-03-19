enum FootballMatchStatus { live, scheduled, finished }

class FootballMatchModel {
  final String id;
  final String homeTeam;
  final String awayTeam;
  final int? homeScore;
  final int? awayScore;
  final FootballMatchStatus status;
  final DateTime? dateTime;
  final String? leagueName;
  final String? embedUrl;
  final String? homeLogoUrl;
  final String? awayLogoUrl;
  final String? venue;
  final String? minute;

  const FootballMatchModel({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    required this.status,
    this.dateTime,
    this.leagueName,
    this.embedUrl,
    this.homeLogoUrl,
    this.awayLogoUrl,
    this.venue,
    this.minute,
  });

  String get scoreText {
    if (status == FootballMatchStatus.scheduled) return 'vs';
    if (homeScore != null && awayScore != null) {
      return '$homeScore - $awayScore';
    }
    return '–';
  }

  factory FootballMatchModel.fromJson(Map<String, dynamic> json) {
    FootballMatchStatus status = FootballMatchStatus.scheduled;
    final statusStr = (json['status'] as String?)?.toLowerCase() ?? '';
    if (statusStr.contains('live') || statusStr == 'in_play') {
      status = FootballMatchStatus.live;
    } else if (statusStr.contains('finished') ||
        statusStr == 'ft' ||
        statusStr == 'ended') {
      status = FootballMatchStatus.finished;
    }

    return FootballMatchModel(
      id: json['id']?.toString() ?? '',
      homeTeam: json['homeTeam'] as String? ??
          json['home_team'] as String? ??
          json['home'] as String? ??
          'Home',
      awayTeam: json['awayTeam'] as String? ??
          json['away_team'] as String? ??
          json['away'] as String? ??
          'Away',
      homeScore:
          _parseInt(json['homeScore'] ?? json['home_score'] ?? json['home_goals']),
      awayScore:
          _parseInt(json['awayScore'] ?? json['away_score'] ?? json['away_goals']),
      status: status,
      dateTime: _parseDate(
          json['dateTime'] ?? json['date_time'] ?? json['time'] ?? json['start']),
      leagueName: json['leagueName'] as String? ??
          json['league_name'] as String? ??
          json['league'] as String?,
      embedUrl: json['embedUrl'] as String? ??
          json['embed_url'] as String? ??
          json['stream_url'] as String?,
      homeLogoUrl: json['homeLogo'] as String? ?? json['home_logo'] as String?,
      awayLogoUrl: json['awayLogo'] as String? ?? json['away_logo'] as String?,
      venue: json['venue'] as String?,
      minute: json['minute'] as String?,
    );
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }
}
