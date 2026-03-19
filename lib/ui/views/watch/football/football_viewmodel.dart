import 'dart:async';

import 'package:template_project/app/app.locator.dart';
import 'package:template_project/ui/common/base_viewmodel.dart';
import 'package:template_project/ui/common/model/football_match_model.dart';
import 'package:template_project/ui/common/model/match_detail_model.dart';
import 'package:template_project/ui/services/football_api_service.dart';

class FootballViewModel extends AppBaseViewModel {
  final _api = locator<FootballApiService>();
  Timer? _refreshTimer;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  FootballMatchStatus? _statusFilter;
  FootballMatchStatus? get statusFilter => _statusFilter;

  String? _leagueFilter;
  String? get leagueFilter => _leagueFilter;

  List<FootballMatchModel> _matches = [];
  List<FootballMatchModel> get matches => _matches;

  List<String> _leagues = [];
  List<String> get leagues => _leagues;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isDetailLoading = false;
  bool get isDetailLoading => _isDetailLoading;

  MatchDetailModel? _matchDetail;
  MatchDetailModel? get matchDetail => _matchDetail;

  int get liveCount =>
      _matches.where((m) => m.status == FootballMatchStatus.live).length;

  Future<void> initialise() async {
    _leagues = _api.getLeagues();
    await loadMatches();
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      loadMatches();
    });
  }

  void onDispose() {
    _refreshTimer?.cancel();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    rebuildUi();
  }

  void setStatusFilter(FootballMatchStatus? value) {
    _statusFilter = value;
    rebuildUi();
  }

  void setLeagueFilter(String? value) {
    _leagueFilter = value;
    rebuildUi();
  }

  Future<void> loadMatches() async {
    _isLoading = true;
    rebuildUi();
    try {
      _matches = await _api.getMatches(
        status: _statusFilter,
        league: _leagueFilter,
        searchQuery: _searchQuery.trim().isEmpty ? null : _searchQuery,
      );
    } catch (_) {}
    _isLoading = false;
    rebuildUi();
  }

  Future<void> loadMatchDetail(FootballMatchModel match) async {
    _isDetailLoading = true;
    _matchDetail = null;
    rebuildUi();
    try {
      _matchDetail = await _api.getMatchDetail(match);
    } catch (_) {}
    _isDetailLoading = false;
    rebuildUi();
  }

  void clearMatchDetail() {
    _matchDetail = null;
    rebuildUi();
  }

  void onSearchSubmitted() => loadMatches();
}
