import 'package:template_project/ui/common/model/football_match_model.dart';

class MatchDetailModel {
  final FootballMatchModel match;
  final TeamDetail? homeDetail;
  final TeamDetail? awayDetail;
  final List<MatchEvent> events;
  final List<OddsData> odds;
  final MatchStats? stats;
  final String? referee;
  final List<HeadToHead> h2h;

  const MatchDetailModel({
    required this.match,
    this.homeDetail,
    this.awayDetail,
    this.events = const [],
    this.odds = const [],
    this.stats,
    this.referee,
    this.h2h = const [],
  });
}

class TeamDetail {
  final String name;
  final String? logoUrl;
  final String? coach;
  final String? stadium;
  final int? founded;
  final String? country;
  final List<String> lineup;

  const TeamDetail({
    required this.name,
    this.logoUrl,
    this.coach,
    this.stadium,
    this.founded,
    this.country,
    this.lineup = const [],
  });
}

class MatchEvent {
  final int minute;
  final String type;
  final String playerName;
  final String teamName;
  final String? assistName;

  const MatchEvent({
    required this.minute,
    required this.type,
    required this.playerName,
    required this.teamName,
    this.assistName,
  });

  String get icon {
    switch (type.toLowerCase()) {
      case 'goal':
        return '\u26BD';
      case 'yellow card':
      case 'yellow':
        return '\uD83D\uDFE8';
      case 'red card':
      case 'red':
        return '\uD83D\uDFE5';
      case 'substitution':
      case 'sub':
        return '\uD83D\uDD04';
      case 'var':
        return '\uD83D\uDCFA';
      default:
        return '\u2022';
    }
  }
}

class OddsData {
  final String bookmaker;
  final double homeWin;
  final double draw;
  final double awayWin;

  const OddsData({
    required this.bookmaker,
    required this.homeWin,
    required this.draw,
    required this.awayWin,
  });
}

class MatchStats {
  final int? homePossession;
  final int? awayPossession;
  final int? homeShots;
  final int? awayShots;
  final int? homeShotsOnTarget;
  final int? awayShotsOnTarget;
  final int? homeCorners;
  final int? awayCorners;
  final int? homeFouls;
  final int? awayFouls;

  const MatchStats({
    this.homePossession,
    this.awayPossession,
    this.homeShots,
    this.awayShots,
    this.homeShotsOnTarget,
    this.awayShotsOnTarget,
    this.homeCorners,
    this.awayCorners,
    this.homeFouls,
    this.awayFouls,
  });
}

class HeadToHead {
  final String homeTeam;
  final String awayTeam;
  final int homeScore;
  final int awayScore;
  final DateTime date;
  final String? competition;

  const HeadToHead({
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.date,
    this.competition,
  });
}
