import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fileshare/ui/common/model/football_match_model.dart';

class FirebaseMatch {
  final String id;
  final String leagueName;
  final String homeTeam;
  final String awayTeam;
  final String? homeLogoUrl;
  final String? awayLogoUrl;
  final String? venue;
  final String matchUrl;
  final DateTime startTime;
  final int durationMinutes;
  final int? homeScore;
  final int? awayScore;

  const FirebaseMatch({
    required this.id,
    required this.leagueName,
    required this.homeTeam,
    required this.awayTeam,
    this.homeLogoUrl,
    this.awayLogoUrl,
    this.venue,
    required this.matchUrl,
    required this.startTime,
    this.durationMinutes = 105,
    this.homeScore,
    this.awayScore,
  });

  DateTime get endTime => startTime.add(Duration(minutes: durationMinutes));

  FootballMatchStatus computeStatus(DateTime serverNow) {
    if (serverNow.isBefore(startTime)) return FootballMatchStatus.scheduled;
    if (serverNow.isAfter(endTime)) return FootballMatchStatus.finished;
    return FootballMatchStatus.live;
  }

  String? computeMinute(DateTime serverNow) {
    if (computeStatus(serverNow) != FootballMatchStatus.live) return null;
    final elapsed = serverNow.difference(startTime).inMinutes;
    if (elapsed >= 45 && elapsed <= 60) return 'HT';
    final displayMin = elapsed > 60 ? elapsed - 15 : elapsed;
    return "$displayMin'";
  }

  Duration? computeCountdown(DateTime serverNow) {
    if (serverNow.isBefore(startTime)) return startTime.difference(serverNow);
    return null;
  }

  String computeScoreText(DateTime serverNow) {
    final status = computeStatus(serverNow);
    if (status == FootballMatchStatus.scheduled) return 'vs';
    if (homeScore != null && awayScore != null) return '$homeScore - $awayScore';
    if (status == FootballMatchStatus.live) return '0 - 0';
    return '-';
  }

  factory FirebaseMatch.fromFirestore(Map<String, dynamic> data) {
    DateTime startTime;
    final raw = data['startTime'];
    if (raw is Timestamp) {
      startTime = raw.toDate();
    } else if (raw is String) {
      startTime = DateTime.tryParse(raw) ?? DateTime.now();
    } else {
      startTime = DateTime.now();
    }

    return FirebaseMatch(
      id: data['id'] as String? ?? '',
      leagueName: data['leagueName'] as String? ?? '',
      homeTeam: data['homeTeam'] as String? ?? 'TBD',
      awayTeam: data['awayTeam'] as String? ?? 'TBD',
      homeLogoUrl: data['homeLogoUrl'] as String?,
      awayLogoUrl: data['awayLogoUrl'] as String?,
      venue: data['venue'] as String?,
      matchUrl: data['matchUrl'] as String? ?? '',
      startTime: startTime,
      durationMinutes: data['durationMinutes'] as int? ?? 105,
      homeScore: data['homeScore'] as int?,
      awayScore: data['awayScore'] as int?,
    );
  }
}
