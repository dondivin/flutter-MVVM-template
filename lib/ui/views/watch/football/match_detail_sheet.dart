import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:template_project/ui/common/model/football_match_model.dart';
import 'package:template_project/ui/common/model/match_detail_model.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';

class MatchDetailSheet extends StatelessWidget {
  final MatchDetailModel detail;

  const MatchDetailSheet({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final match = detail.match;

    return Container(
      height: screenHeight * 0.9,
      decoration: BoxDecoration(
        color: adaptiveBackground(context),
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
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
            child: DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  _buildScoreHeader(context, theme, match),
                  TabBar(
                    labelColor: theme.colorScheme.primary,
                    unselectedLabelColor: theme.hintColor,
                    indicatorColor: theme.colorScheme.primary,
                    labelStyle: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                    tabs: const [
                      Tab(text: 'Info'),
                      Tab(text: 'Events'),
                      Tab(text: 'Stats'),
                      Tab(text: 'Odds'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildInfoTab(theme),
                        _buildEventsTab(theme),
                        _buildStatsTab(theme),
                        _buildOddsTab(theme),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreHeader(
      BuildContext context, ThemeData theme, FootballMatchModel match) {
    final isLive = match.status == FootballMatchStatus.live;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          if (match.leagueName != null)
            Text(
              match.leagueName!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _teamLogo(match.homeLogoUrl, 40),
                    const SizedBox(height: 6),
                    Text(
                      match.homeTeam,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: isLive
                          ? Colors.red.withValues(alpha: 0.1)
                          : theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      match.scoreText,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isLive ? Colors.red : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (isLive && match.minute != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        match.minute!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    Text(
                      match.status == FootballMatchStatus.finished
                          ? 'Full Time'
                          : _formatKickoff(match.dateTime),
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.hintColor,
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Column(
                  children: [
                    _teamLogo(match.awayLogoUrl, 40),
                    const SizedBox(height: 6),
                    Text(
                      match.awayTeam,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Info tab
  // ---------------------------------------------------------------------------

  Widget _buildInfoTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (detail.match.venue != null)
          _infoRow(theme, Icons.stadium, 'Stadium', detail.match.venue!),
        if (detail.referee != null)
          _infoRow(theme, Icons.sports, 'Referee', detail.referee!),
        if (detail.homeDetail?.coach != null)
          _infoRow(theme, Icons.person, '${detail.match.homeTeam} Coach',
              detail.homeDetail!.coach!),
        if (detail.awayDetail?.coach != null)
          _infoRow(theme, Icons.person_outline,
              '${detail.match.awayTeam} Coach', detail.awayDetail!.coach!),
        if (detail.homeDetail != null &&
            detail.homeDetail!.lineup.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('${detail.match.homeTeam} Lineup',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...detail.homeDetail!.lineup
              .map((p) => _lineupPlayer(theme, p)),
        ],
        if (detail.awayDetail != null &&
            detail.awayDetail!.lineup.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('${detail.match.awayTeam} Lineup',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...detail.awayDetail!.lineup
              .map((p) => _lineupPlayer(theme, p)),
        ],
        if (detail.h2h.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Head to Head',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...detail.h2h.map((h) => _h2hRow(theme, h)),
        ],
      ],
    );
  }

  Widget _infoRow(
      ThemeData theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.hintColor),
          const SizedBox(width: 10),
          Text('$label: ',
              style: TextStyle(color: theme.hintColor, fontSize: 13)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _lineupPlayer(ThemeData theme, String name) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 14, color: Colors.grey),
          const SizedBox(width: 8),
          Text(name, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _h2hRow(ThemeData theme, HeadToHead h) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: 2,
          intensity: 0.5,
          boxShape:
              NeumorphicBoxShape.roundRect(BorderRadius.circular(10)),
        ),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Expanded(
              child: Text(h.homeTeam,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.right),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${h.homeScore} - ${h.awayScore}',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
            Expanded(
              child: Text(h.awayTeam,
                  style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Events tab
  // ---------------------------------------------------------------------------

  Widget _buildEventsTab(ThemeData theme) {
    if (detail.events.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_note, size: 48, color: theme.hintColor),
            const SizedBox(height: 12),
            Text(
              detail.match.status == FootballMatchStatus.scheduled
                  ? 'Match hasn\'t started yet'
                  : 'No events recorded',
              style: TextStyle(color: theme.hintColor),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: detail.events.length,
      itemBuilder: (context, index) {
        final event = detail.events[index];
        final isHome = event.teamName == detail.match.homeTeam;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                child: Text(
                  "${event.minute}'",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: theme.hintColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Text(event.icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: isHome
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.end,
                  children: [
                    Text(
                      event.playerName,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    if (event.assistName != null)
                      Text(
                        'Assist: ${event.assistName}',
                        style: TextStyle(
                            fontSize: 11, color: theme.hintColor),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Stats tab
  // ---------------------------------------------------------------------------

  Widget _buildStatsTab(ThemeData theme) {
    final stats = detail.stats;
    if (stats == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bar_chart, size: 48, color: theme.hintColor),
            const SizedBox(height: 12),
            Text('No stats available',
                style: TextStyle(color: theme.hintColor)),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (stats.homePossession != null)
          _statBar(theme, 'Possession', '${stats.homePossession}%',
              '${stats.awayPossession}%',
              stats.homePossession! / 100, stats.awayPossession! / 100),
        if (stats.homeShots != null)
          _statBar(theme, 'Shots', '${stats.homeShots}',
              '${stats.awayShots}',
              _ratio(stats.homeShots!, stats.awayShots!), 
              _ratio(stats.awayShots!, stats.homeShots!)),
        if (stats.homeShotsOnTarget != null)
          _statBar(theme, 'Shots on Target', '${stats.homeShotsOnTarget}',
              '${stats.awayShotsOnTarget}',
              _ratio(stats.homeShotsOnTarget!, stats.awayShotsOnTarget!),
              _ratio(stats.awayShotsOnTarget!, stats.homeShotsOnTarget!)),
        if (stats.homeCorners != null)
          _statBar(theme, 'Corners', '${stats.homeCorners}',
              '${stats.awayCorners}',
              _ratio(stats.homeCorners!, stats.awayCorners!),
              _ratio(stats.awayCorners!, stats.homeCorners!)),
        if (stats.homeFouls != null)
          _statBar(theme, 'Fouls', '${stats.homeFouls}',
              '${stats.awayFouls}',
              _ratio(stats.homeFouls!, stats.awayFouls!),
              _ratio(stats.awayFouls!, stats.homeFouls!)),
      ],
    );
  }

  double _ratio(int a, int b) {
    if (a + b == 0) return 0.5;
    return a / (a + b);
  }

  Widget _statBar(ThemeData theme, String label, String homeVal,
      String awayVal, double homeRatio, double awayRatio) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(homeVal,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
              Text(label,
                  style:
                      TextStyle(color: theme.hintColor, fontSize: 12)),
              Text(awayVal,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: (homeRatio * 100).round().clamp(1, 99),
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(3)),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                flex: (awayRatio * 100).round().clamp(1, 99),
                child: Container(
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.horizontal(
                        right: Radius.circular(3)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Odds tab
  // ---------------------------------------------------------------------------

  Widget _buildOddsTab(ThemeData theme) {
    if (detail.odds.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.casino, size: 48, color: theme.hintColor),
            const SizedBox(height: 12),
            Text('No odds available',
                style: TextStyle(color: theme.hintColor)),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Expanded(
                  flex: 3,
                  child: Text('Bookmaker',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 12))),
              Expanded(
                  child: Text('1',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: theme.colorScheme.primary))),
              Expanded(
                  child: Text('X',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: theme.hintColor))),
              const Expanded(
                  child: Text('2',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: Colors.red))),
            ],
          ),
        ),
        ...detail.odds.map((o) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 2,
                  intensity: 0.4,
                  boxShape: NeumorphicBoxShape.roundRect(
                      BorderRadius.circular(10)),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(o.bookmaker,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    Expanded(
                      child: _oddChip(
                          o.homeWin, theme.colorScheme.primary),
                    ),
                    Expanded(child: _oddChip(o.draw, theme.hintColor)),
                    Expanded(child: _oddChip(o.awayWin, Colors.red)),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Widget _oddChip(double odd, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        odd.toStringAsFixed(2),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: color,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Widget _teamLogo(String? url, double size) {
    if (url == null || url.isEmpty) {
      return Icon(Icons.shield_outlined, size: size, color: Colors.grey);
    }
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorWidget: (_, __, ___) =>
          Icon(Icons.shield_outlined, size: size, color: Colors.grey),
    );
  }

  String _formatKickoff(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final matchDay = DateTime(dt.year, dt.month, dt.day);
    final time =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    if (matchDay == today) return 'Today $time';
    if (matchDay == today.add(const Duration(days: 1))) {
      return 'Tomorrow $time';
    }
    return '${dt.day}/${dt.month} $time';
  }
}
