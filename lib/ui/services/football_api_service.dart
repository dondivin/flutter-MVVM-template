import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/model/football_match_model.dart';
import 'package:template_project/ui/common/model/match_detail_model.dart';
import 'package:template_project/ui/services/environment_service.dart';
import 'package:template_project/ui/services/http_service.dart';
import 'package:template_project/ui/services/logger_service.dart';

class FootballApiService {
  HttpService get _http => locator<HttpService>();

  /// API-Football via RapidAPI -- the most comprehensive free football API.
  /// Free tier: 100 requests/day. Sign up at https://www.api-football.com
  static const _afBaseUrl = 'https://v3.football.api-sports.io';

  String get _apiKey => EnvironmentService.config.apiFootballKey;
  bool get _hasApiKey => _apiKey.isNotEmpty;

  Map<String, String> get _headers => {
        'x-apisports-key': _apiKey,
      };

  // ---------------------------------------------------------------------------
  // Matches list
  // ---------------------------------------------------------------------------

  Future<List<FootballMatchModel>> getMatches({
    FootballMatchStatus? status,
    String? league,
    DateTime? date,
    String? searchQuery,
  }) async {
    if (!_hasApiKey) {
      return _getRealisticMatches(
          status: status, league: league, searchQuery: searchQuery);
    }

    try {
      final today = date ?? DateTime.now();
      final dateStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      final params = <String, String>{'date': dateStr};
      if (status == FootballMatchStatus.live) {
        params['live'] = 'all';
        params.remove('date');
      }

      final uri = Uri.parse('$_afBaseUrl/fixtures').replace(
        queryParameters: params,
      );
      final data = await _http.getJson(uri, headers: _headers);
      final fixtures = data['response'] as List<dynamic>? ?? [];

      var matches = fixtures.map((f) {
        final fixture = f as Map<String, dynamic>;
        final fx = fixture['fixture'] as Map<String, dynamic>? ?? {};
        final teams = fixture['teams'] as Map<String, dynamic>? ?? {};
        final goals = fixture['goals'] as Map<String, dynamic>? ?? {};
        final leagueData = fixture['league'] as Map<String, dynamic>? ?? {};
        final home = teams['home'] as Map<String, dynamic>? ?? {};
        final away = teams['away'] as Map<String, dynamic>? ?? {};
        final fxStatus = fx['status'] as Map<String, dynamic>? ?? {};
        final shortStatus = fxStatus['short'] as String? ?? '';

        return FootballMatchModel(
          id: (fx['id'] as int?)?.toString() ?? '',
          homeTeam: home['name'] as String? ?? 'TBD',
          awayTeam: away['name'] as String? ?? 'TBD',
          homeScore: goals['home'] as int?,
          awayScore: goals['away'] as int?,
          status: _mapApiStatus(shortStatus),
          dateTime: DateTime.tryParse(fx['date'] as String? ?? '') ??
              DateTime.now(),
          leagueName: leagueData['name'] as String?,
          homeLogoUrl: home['logo'] as String?,
          awayLogoUrl: away['logo'] as String?,
          venue: (fx['venue'] as Map<String, dynamic>?)?['name'] as String?,
          minute: fxStatus['elapsed'] != null
              ? "${fxStatus['elapsed']}'"
              : null,
        );
      }).toList();

      if (status != null && status != FootballMatchStatus.live) {
        matches = matches.where((m) => m.status == status).toList();
      }
      if (league != null && league.isNotEmpty) {
        matches =
            matches.where((m) => m.leagueName == league).toList();
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        matches = matches.where((m) {
          return m.homeTeam.toLowerCase().contains(q) ||
              m.awayTeam.toLowerCase().contains(q) ||
              (m.leagueName?.toLowerCase().contains(q) ?? false);
        }).toList();
      }
      return matches;
    } catch (e) {
      LoggerService.warning('FootballApiService getMatches failed: $e',
          tag: 'Football');
      return _getRealisticMatches(
          status: status, league: league, searchQuery: searchQuery);
    }
  }

  // ---------------------------------------------------------------------------
  // Match detail with events, stats, odds, lineups
  // ---------------------------------------------------------------------------

  Future<MatchDetailModel> getMatchDetail(FootballMatchModel match) async {
    if (!_hasApiKey) return _getMockMatchDetail(match);

    try {
      final results = await Future.wait([
        _fetchFixtureDetail(match.id),
        _fetchOdds(match.id),
      ]);
      final fixtureData = results[0] as Map<String, dynamic>?;
      final oddsData = results[1] as List<OddsData>;

      if (fixtureData == null) return _getMockMatchDetail(match);

      final fx = fixtureData['fixture'] as Map<String, dynamic>? ?? {};
      final teams = fixtureData['teams'] as Map<String, dynamic>? ?? {};
      final events = fixtureData['events'] as List<dynamic>? ?? [];
      final lineups = fixtureData['lineups'] as List<dynamic>? ?? [];
      final statistics =
          fixtureData['statistics'] as List<dynamic>? ?? [];

      final home = teams['home'] as Map<String, dynamic>? ?? {};

      TeamDetail? homeDetail;
      TeamDetail? awayDetail;

      if (lineups.isNotEmpty) {
        final homeLineup = lineups.firstWhere(
          (l) =>
              (l as Map<String, dynamic>)['team']?['id'] == home['id'],
          orElse: () => lineups.first,
        ) as Map<String, dynamic>;
        final awayLineup = lineups.length > 1
            ? lineups.last as Map<String, dynamic>
            : <String, dynamic>{};

        homeDetail = _parseTeamDetail(homeLineup);
        if (awayLineup.isNotEmpty) {
          awayDetail = _parseTeamDetail(awayLineup);
        }
      }

      final matchEvents = events.map((e) {
        final ev = e as Map<String, dynamic>;
        final team = ev['team'] as Map<String, dynamic>? ?? {};
        final player = ev['player'] as Map<String, dynamic>? ?? {};
        final assist = ev['assist'] as Map<String, dynamic>? ?? {};
        return MatchEvent(
          minute: ev['time']?['elapsed'] as int? ?? 0,
          type: ev['type'] as String? ?? '',
          playerName: player['name'] as String? ?? '',
          teamName: team['name'] as String? ?? '',
          assistName: assist['name'] as String?,
        );
      }).toList();

      MatchStats? stats;
      if (statistics.length >= 2) {
        stats = _parseStats(
          statistics[0] as Map<String, dynamic>,
          statistics[1] as Map<String, dynamic>,
        );
      }

      return MatchDetailModel(
        match: match,
        homeDetail: homeDetail,
        awayDetail: awayDetail,
        events: matchEvents,
        odds: oddsData,
        stats: stats,
        referee: fx['referee'] as String?,
      );
    } catch (e) {
      LoggerService.warning('getMatchDetail failed: $e', tag: 'Football');
      return _getMockMatchDetail(match);
    }
  }

  Future<Map<String, dynamic>?> _fetchFixtureDetail(String fixtureId) async {
    try {
      final uri = Uri.parse('$_afBaseUrl/fixtures').replace(
        queryParameters: {'id': fixtureId},
      );
      final data = await _http.getJson(uri, headers: _headers);
      final response = data['response'] as List<dynamic>? ?? [];
      if (response.isEmpty) return null;
      return response.first as Map<String, dynamic>;
    } catch (e) {
      LoggerService.warning('_fetchFixtureDetail failed: $e',
          tag: 'Football');
      return null;
    }
  }

  Future<List<OddsData>> _fetchOdds(String fixtureId) async {
    try {
      final uri = Uri.parse('$_afBaseUrl/odds').replace(
        queryParameters: {'fixture': fixtureId, 'bookmaker': '8'},
      );
      final data = await _http.getJson(uri, headers: _headers);
      final response = data['response'] as List<dynamic>? ?? [];
      if (response.isEmpty) return [];

      final bookmakers = (response.first
              as Map<String, dynamic>)['bookmakers'] as List<dynamic>? ??
          [];
      final result = <OddsData>[];

      for (final bm in bookmakers) {
        final bmMap = bm as Map<String, dynamic>;
        final bets = bmMap['bets'] as List<dynamic>? ?? [];
        final matchWinner = bets.firstWhere(
          (b) => (b as Map<String, dynamic>)['name'] == 'Match Winner',
          orElse: () => null,
        );
        if (matchWinner == null) continue;
        final values =
            (matchWinner as Map<String, dynamic>)['values'] as List<dynamic>? ??
                [];
        double homeOdd = 0, drawOdd = 0, awayOdd = 0;
        for (final v in values) {
          final vm = v as Map<String, dynamic>;
          final odd = double.tryParse(vm['odd']?.toString() ?? '') ?? 0;
          if (vm['value'] == 'Home') homeOdd = odd;
          if (vm['value'] == 'Draw') drawOdd = odd;
          if (vm['value'] == 'Away') awayOdd = odd;
        }
        result.add(OddsData(
          bookmaker: bmMap['name'] as String? ?? '',
          homeWin: homeOdd,
          draw: drawOdd,
          awayWin: awayOdd,
        ));
      }
      return result;
    } catch (e) {
      LoggerService.warning('_fetchOdds failed: $e', tag: 'Football');
      return [];
    }
  }

  TeamDetail _parseTeamDetail(Map<String, dynamic> lineupData) {
    final team = lineupData['team'] as Map<String, dynamic>? ?? {};
    final coach = lineupData['coach'] as Map<String, dynamic>? ?? {};
    final startXI = lineupData['startXI'] as List<dynamic>? ?? [];
    final players = startXI
        .map((p) {
          final pl = (p as Map<String, dynamic>)['player']
              as Map<String, dynamic>? ??
              {};
          return pl['name'] as String? ?? '';
        })
        .where((n) => n.isNotEmpty)
        .toList();

    return TeamDetail(
      name: team['name'] as String? ?? '',
      logoUrl: team['logo'] as String?,
      coach: coach['name'] as String?,
      lineup: players,
    );
  }

  MatchStats _parseStats(
      Map<String, dynamic> homeStat, Map<String, dynamic> awayStat) {
    final hs = homeStat['statistics'] as List<dynamic>? ?? [];
    final as_ = awayStat['statistics'] as List<dynamic>? ?? [];

    int? findStat(List<dynamic> stats, String type) {
      for (final s in stats) {
        final sm = s as Map<String, dynamic>;
        if (sm['type'] == type) {
          final val = sm['value'];
          if (val is int) return val;
          if (val is String) {
            return int.tryParse(val.replaceAll('%', ''));
          }
        }
      }
      return null;
    }

    return MatchStats(
      homePossession: findStat(hs, 'Ball Possession'),
      awayPossession: findStat(as_, 'Ball Possession'),
      homeShots: findStat(hs, 'Total Shots'),
      awayShots: findStat(as_, 'Total Shots'),
      homeShotsOnTarget: findStat(hs, 'Shots on Goal'),
      awayShotsOnTarget: findStat(as_, 'Shots on Goal'),
      homeCorners: findStat(hs, 'Corner Kicks'),
      awayCorners: findStat(as_, 'Corner Kicks'),
      homeFouls: findStat(hs, 'Fouls'),
      awayFouls: findStat(as_, 'Fouls'),
    );
  }

  FootballMatchStatus _mapApiStatus(String shortStatus) {
    switch (shortStatus) {
      case '1H':
      case '2H':
      case 'HT':
      case 'ET':
      case 'P':
      case 'BT':
      case 'LIVE':
        return FootballMatchStatus.live;
      case 'FT':
      case 'AET':
      case 'PEN':
        return FootballMatchStatus.finished;
      default:
        return FootballMatchStatus.scheduled;
    }
  }

  // ---------------------------------------------------------------------------
  // Mock match detail
  // ---------------------------------------------------------------------------

  MatchDetailModel _getMockMatchDetail(FootballMatchModel match) {
    final isLive = match.status == FootballMatchStatus.live;
    final isFinished = match.status == FootballMatchStatus.finished;

    final events = <MatchEvent>[];
    if (isLive || isFinished) {
      if (match.homeScore != null && match.homeScore! > 0) {
        for (int i = 0; i < match.homeScore!; i++) {
          events.add(MatchEvent(
            minute: 15 + (i * 25),
            type: 'Goal',
            playerName: _mockPlayer(match.homeTeam, i),
            teamName: match.homeTeam,
          ));
        }
      }
      if (match.awayScore != null && match.awayScore! > 0) {
        for (int i = 0; i < match.awayScore!; i++) {
          events.add(MatchEvent(
            minute: 30 + (i * 20),
            type: 'Goal',
            playerName: _mockPlayer(match.awayTeam, i),
            teamName: match.awayTeam,
          ));
        }
      }
      events.add(MatchEvent(
        minute: 45,
        type: 'Yellow Card',
        playerName: _mockPlayer(match.awayTeam, 3),
        teamName: match.awayTeam,
      ));
      events.sort((a, b) => a.minute.compareTo(b.minute));
    }

    final odds = [
      OddsData(
        bookmaker: 'Bet365',
        homeWin: match.status == FootballMatchStatus.scheduled ? 1.85 : 1.75,
        draw: 3.40,
        awayWin: match.status == FootballMatchStatus.scheduled ? 4.20 : 4.50,
      ),
      OddsData(
        bookmaker: '1xBet',
        homeWin: match.status == FootballMatchStatus.scheduled ? 1.90 : 1.80,
        draw: 3.35,
        awayWin: match.status == FootballMatchStatus.scheduled ? 4.10 : 4.40,
      ),
      OddsData(
        bookmaker: 'William Hill',
        homeWin: match.status == FootballMatchStatus.scheduled ? 1.87 : 1.78,
        draw: 3.50,
        awayWin: match.status == FootballMatchStatus.scheduled ? 4.15 : 4.55,
      ),
    ];

    MatchStats? stats;
    if (isLive || isFinished) {
      stats = const MatchStats(
        homePossession: 58,
        awayPossession: 42,
        homeShots: 14,
        awayShots: 8,
        homeShotsOnTarget: 6,
        awayShotsOnTarget: 3,
        homeCorners: 7,
        awayCorners: 4,
        homeFouls: 11,
        awayFouls: 13,
      );
    }

    final h2h = [
      HeadToHead(
        homeTeam: match.homeTeam,
        awayTeam: match.awayTeam,
        homeScore: 2,
        awayScore: 0,
        date: DateTime.now().subtract(const Duration(days: 90)),
        competition: match.leagueName,
      ),
      HeadToHead(
        homeTeam: match.awayTeam,
        awayTeam: match.homeTeam,
        homeScore: 1,
        awayScore: 1,
        date: DateTime.now().subtract(const Duration(days: 210)),
        competition: match.leagueName,
      ),
      HeadToHead(
        homeTeam: match.homeTeam,
        awayTeam: match.awayTeam,
        homeScore: 3,
        awayScore: 1,
        date: DateTime.now().subtract(const Duration(days: 380)),
        competition: match.leagueName,
      ),
    ];

    return MatchDetailModel(
      match: match,
      homeDetail: TeamDetail(
        name: match.homeTeam,
        logoUrl: match.homeLogoUrl,
        coach: _mockCoach(match.homeTeam),
        stadium: match.venue,
      ),
      awayDetail: TeamDetail(
        name: match.awayTeam,
        logoUrl: match.awayLogoUrl,
        coach: _mockCoach(match.awayTeam),
      ),
      events: events,
      odds: odds,
      stats: stats,
      referee: 'A. Taylor',
      h2h: h2h,
    );
  }

  String _mockPlayer(String team, int index) {
    const players = {
      'Manchester City': ['Haaland', 'De Bruyne', 'Foden', 'Rodri'],
      'Arsenal': ['Saka', 'Saliba', 'Rice', 'Odegaard'],
      'Real Madrid': ['Vinicius Jr', 'Bellingham', 'Valverde', 'Modric'],
      'Barcelona': ['Lewandowski', 'Pedri', 'Gavi', 'Raphinha'],
      'Liverpool': ['Salah', 'Nunez', 'Szoboszlai', 'Van Dijk'],
      'Chelsea': ['Palmer', 'Jackson', 'Caicedo', 'Enzo'],
      'Bayern Munich': ['Kane', 'Sane', 'Musiala', 'Kimmich'],
      'PSG': ['Dembele', 'Barcola', 'Vitinha', 'Marquinhos'],
      'Manchester United': ['Hojlund', 'Rashford', 'Fernandes', 'Casemiro'],
      'Tottenham': ['Son', 'Maddison', 'Richarlison', 'Romero'],
      'AC Milan': ['Leao', 'Giroud', 'Reijnders', 'Theo'],
      'Inter Milan': ['Lautaro', 'Thuram', 'Barella', 'Bastoni'],
      'Juventus': ['Vlahovic', 'Chiesa', 'Locatelli', 'Bremer'],
      'Napoli': ['Osimhen', 'Kvaratskhelia', 'Di Lorenzo', 'Lobotka'],
      'Borussia Dortmund': ['Adeyemi', 'Brandt', 'Reus', 'Hummels'],
      'Marseille': ['Aubameyang', 'Sanchez', 'Guendouzi', 'Clauss'],
      'Atletico Madrid': ['Griezmann', 'Morata', 'Koke', 'Savic'],
      'Sevilla': ['Ramos', 'Ocampos', 'Rakitic', 'Fernando'],
      'Benfica': ['Di Maria', 'Rafa', 'Joao Mario', 'Otamendi'],
      'Porto': ['Galeno', 'Taremi', 'Evanilson', 'Pepe'],
      'Ajax': ['Bergwijn', 'Berghuis', 'Taylor', 'Timber'],
      'PSV': ['De Jong', 'Til', 'Veerman', 'Obispo'],
      'Celtic': ['Furuhashi', 'Hatate', 'Abada', 'McGregor'],
      'Rangers': ['Tavernier', 'Morelos', 'Kent', 'Lundstram'],
    };
    final list = players[team] ?? ['Player ${index + 1}'];
    return list[index % list.length];
  }

  String _mockCoach(String team) {
    const coaches = {
      'Manchester City': 'P. Guardiola',
      'Arsenal': 'M. Arteta',
      'Real Madrid': 'C. Ancelotti',
      'Barcelona': 'H. Flick',
      'Liverpool': 'A. Slot',
      'Chelsea': 'E. Maresca',
      'Bayern Munich': 'V. Kompany',
      'PSG': 'L. Enrique',
      'Manchester United': 'R. Amorim',
      'Tottenham': 'A. Postecoglou',
      'AC Milan': 'S. Pioli',
      'Inter Milan': 'S. Inzaghi',
      'Juventus': 'M. Allegri',
      'Napoli': 'R. Calzona',
    };
    return coaches[team] ?? 'Coach';
  }

  // ---------------------------------------------------------------------------
  // Realistic mock matches
  // ---------------------------------------------------------------------------

  List<FootballMatchModel> _getRealisticMatches({
    FootballMatchStatus? status,
    String? league,
    String? searchQuery,
  }) {
    final now = DateTime.now();
    final all = [
      FootballMatchModel(
        id: '1', homeTeam: 'Manchester City', awayTeam: 'Arsenal',
        homeScore: 2, awayScore: 1, status: FootballMatchStatus.live,
        dateTime: now, leagueName: 'Premier League', venue: 'Etihad Stadium',
        minute: "67'",
        homeLogoUrl: 'https://crests.football-data.org/65.png',
        awayLogoUrl: 'https://crests.football-data.org/57.png',
      ),
      FootballMatchModel(
        id: '2', homeTeam: 'Real Madrid', awayTeam: 'Barcelona',
        homeScore: 1, awayScore: 1, status: FootballMatchStatus.live,
        dateTime: now, leagueName: 'La Liga', venue: 'Santiago Bernabéu',
        minute: "42'",
        homeLogoUrl: 'https://crests.football-data.org/86.png',
        awayLogoUrl: 'https://crests.football-data.org/81.png',
      ),
      FootballMatchModel(
        id: '3', homeTeam: 'Liverpool', awayTeam: 'Chelsea',
        status: FootballMatchStatus.scheduled,
        dateTime: now.add(const Duration(hours: 3)),
        leagueName: 'Premier League', venue: 'Anfield',
        homeLogoUrl: 'https://crests.football-data.org/64.png',
        awayLogoUrl: 'https://crests.football-data.org/61.png',
      ),
      FootballMatchModel(
        id: '4', homeTeam: 'Bayern Munich', awayTeam: 'Borussia Dortmund',
        status: FootballMatchStatus.scheduled,
        dateTime: now.add(const Duration(hours: 5)),
        leagueName: 'Bundesliga', venue: 'Allianz Arena',
        homeLogoUrl: 'https://crests.football-data.org/5.png',
        awayLogoUrl: 'https://crests.football-data.org/4.png',
      ),
      FootballMatchModel(
        id: '5', homeTeam: 'PSG', awayTeam: 'Marseille',
        homeScore: 3, awayScore: 0, status: FootballMatchStatus.finished,
        dateTime: now.subtract(const Duration(hours: 3)),
        leagueName: 'Ligue 1', venue: 'Parc des Princes',
        homeLogoUrl: 'https://crests.football-data.org/524.png',
        awayLogoUrl: 'https://crests.football-data.org/516.png',
      ),
      FootballMatchModel(
        id: '6', homeTeam: 'AC Milan', awayTeam: 'Inter Milan',
        homeScore: 1, awayScore: 2, status: FootballMatchStatus.finished,
        dateTime: now.subtract(const Duration(hours: 5)),
        leagueName: 'Serie A', venue: 'San Siro',
        homeLogoUrl: 'https://crests.football-data.org/98.png',
        awayLogoUrl: 'https://crests.football-data.org/108.png',
      ),
      FootballMatchModel(
        id: '7', homeTeam: 'Juventus', awayTeam: 'Napoli',
        status: FootballMatchStatus.scheduled,
        dateTime: now.add(const Duration(days: 1, hours: 2)),
        leagueName: 'Serie A', venue: 'Allianz Stadium',
        homeLogoUrl: 'https://crests.football-data.org/109.png',
        awayLogoUrl: 'https://crests.football-data.org/113.png',
      ),
      FootballMatchModel(
        id: '8', homeTeam: 'Manchester United', awayTeam: 'Tottenham',
        homeScore: 0, awayScore: 0, status: FootballMatchStatus.live,
        dateTime: now, leagueName: 'Premier League', venue: 'Old Trafford',
        minute: "23'",
        homeLogoUrl: 'https://crests.football-data.org/66.png',
        awayLogoUrl: 'https://crests.football-data.org/73.png',
      ),
      FootballMatchModel(
        id: '9', homeTeam: 'Atletico Madrid', awayTeam: 'Sevilla',
        homeScore: 2, awayScore: 2, status: FootballMatchStatus.finished,
        dateTime: now.subtract(const Duration(hours: 4)),
        leagueName: 'La Liga', venue: 'Wanda Metropolitano',
        homeLogoUrl: 'https://crests.football-data.org/78.png',
        awayLogoUrl: 'https://crests.football-data.org/559.png',
      ),
      FootballMatchModel(
        id: '10', homeTeam: 'Ajax', awayTeam: 'PSV',
        status: FootballMatchStatus.scheduled,
        dateTime: now.add(const Duration(days: 2)),
        leagueName: 'Eredivisie', venue: 'Johan Cruyff Arena',
        homeLogoUrl: 'https://crests.football-data.org/678.png',
        awayLogoUrl: 'https://crests.football-data.org/674.png',
      ),
      FootballMatchModel(
        id: '11', homeTeam: 'Benfica', awayTeam: 'Porto',
        homeScore: 1, awayScore: 0, status: FootballMatchStatus.live,
        dateTime: now, leagueName: 'Primeira Liga',
        venue: 'Estádio da Luz', minute: "78'",
        homeLogoUrl: 'https://crests.football-data.org/1903.png',
        awayLogoUrl: 'https://crests.football-data.org/503.png',
      ),
      FootballMatchModel(
        id: '12', homeTeam: 'Celtic', awayTeam: 'Rangers',
        homeScore: 3, awayScore: 1, status: FootballMatchStatus.finished,
        dateTime: now.subtract(const Duration(hours: 6)),
        leagueName: 'Scottish Premiership',
      ),
    ];

    var filtered = all;
    if (status != null) {
      filtered = filtered.where((m) => m.status == status).toList();
    }
    if (league != null && league.isNotEmpty) {
      filtered = filtered.where((m) => m.leagueName == league).toList();
    }
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      filtered = filtered.where((m) {
        return m.homeTeam.toLowerCase().contains(q) ||
            m.awayTeam.toLowerCase().contains(q) ||
            (m.leagueName?.toLowerCase().contains(q) ?? false);
      }).toList();
    }
    return filtered;
  }

  List<String> getLeagues() {
    return [
      'Premier League', 'La Liga', 'Serie A', 'Bundesliga',
      'Ligue 1', 'Eredivisie', 'Primeira Liga', 'Scottish Premiership',
    ];
  }
}
