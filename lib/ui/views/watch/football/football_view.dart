import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/neumorphic_select.dart';
import 'package:template_project/ui/common/components/skeleton_loader.dart';
import 'package:template_project/ui/common/model/football_match_model.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';
import 'package:template_project/ui/views/watch/football/football_viewmodel.dart';
import 'package:template_project/ui/views/watch/football/match_detail_sheet.dart';

class FootballView extends StackedView<FootballViewModel> {
  const FootballView({super.key});

  @override
  Widget builder(
      BuildContext context, FootballViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (viewModel.liveCount > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.red.shade700,
                          Colors.red.shade500,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${viewModel.liveCount} LIVE NOW',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              AdaptiveNeu(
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
                    hintText: 'Search teams or league...',
                    hintStyle: TextStyle(color: theme.hintColor),
                    prefixIcon: Icon(Icons.search_rounded,
                        color: theme.colorScheme.primary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: NeumorphicSelect(
                      items: const ['All', 'Live', 'Scheduled', 'Finished'],
                      selectedValue: viewModel.statusFilter == null
                          ? 'All'
                          : viewModel.statusFilter == FootballMatchStatus.live
                              ? 'Live'
                              : viewModel.statusFilter ==
                                      FootballMatchStatus.scheduled
                                  ? 'Scheduled'
                                  : 'Finished',
                      hint: 'Status',
                      onChanged: (v) {
                        if (v == 'All') {
                          viewModel.setStatusFilter(null);
                        } else if (v == 'Live') {
                          viewModel
                              .setStatusFilter(FootballMatchStatus.live);
                        } else if (v == 'Scheduled') {
                          viewModel.setStatusFilter(
                              FootballMatchStatus.scheduled);
                        } else if (v == 'Finished') {
                          viewModel.setStatusFilter(
                              FootballMatchStatus.finished);
                        }
                        viewModel.loadMatches();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NeumorphicSelect(
                      items: ['All', ...viewModel.leagues],
                      selectedValue: viewModel.leagueFilter ?? 'All',
                      hint: 'League',
                      onChanged: (v) {
                        viewModel.setLeagueFilter(v == 'All' ? null : v);
                        viewModel.loadMatches();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: viewModel.isLoading
              ? _buildSkeleton()
              : viewModel.matches.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.sports_soccer,
                              size: 64, color: theme.hintColor),
                          const SizedBox(height: 12),
                          Text('No matches found',
                              style: TextStyle(
                                  color: theme.hintColor, fontSize: 16)),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: viewModel.loadMatches,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 16),
                        itemCount: viewModel.matches.length,
                        itemBuilder: (context, index) {
                          final match = viewModel.matches[index];
                          return GestureDetector(
                            onTap: () => _openMatchDetail(
                                context, viewModel, match),
                            child: _MatchCard(match: match, theme: theme),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  void _openMatchDetail(BuildContext context, FootballViewModel viewModel,
      FootballMatchModel match) async {
    viewModel.loadMatchDetail(match);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ViewModelBuilder<FootballViewModel>.nonReactive(
        viewModelBuilder: () => viewModel,
        disposeViewModel: false,
        builder: (ctx, vm, _) {
          if (vm.isDetailLoading || vm.matchDetail == null) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.5,
              decoration: BoxDecoration(
                color: adaptiveBackground(context),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: const Center(child: CircularProgressIndicator()),
            );
          }
          return MatchDetailSheet(detail: vm.matchDetail!);
        },
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8),
      itemCount: 5,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: SkeletonCard(height: 100),
      ),
    );
  }

  @override
  FootballViewModel viewModelBuilder(BuildContext context) =>
      FootballViewModel();

  @override
  void onViewModelReady(FootballViewModel viewModel) =>
      viewModel.initialise();

  @override
  void onDispose(FootballViewModel viewModel) {
    viewModel.onDispose();
    super.onDispose(viewModel);
  }
}

class _MatchCard extends StatelessWidget {
  final FootballMatchModel match;
  final ThemeData theme;

  const _MatchCard({required this.match, required this.theme});

  @override
  Widget build(BuildContext context) {
    final isLive = match.status == FootballMatchStatus.live;
    final isFinished = match.status == FootballMatchStatus.finished;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: 4,
          intensity: 0.6,
          boxShape:
              NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
          border: isLive
              ? NeumorphicBorder(
                  color: Colors.red.withValues(alpha: 0.3), width: 1.5)
              : const NeumorphicBorder.none(),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (match.leagueName != null)
                  Expanded(
                    child: Text(
                      match.leagueName!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (isLive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          match.minute ?? 'LIVE',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (isFinished)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: theme.hintColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'FT',
                      style: TextStyle(
                        color: theme.hintColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      _teamLogo(match.homeLogoUrl),
                      const SizedBox(height: 4),
                      Text(
                        match.homeTeam,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 60),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isLive
                        ? Colors.red.withValues(alpha: 0.1)
                        : theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    match.scoreText,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isLive ? Colors.red : null,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      _teamLogo(match.awayLogoUrl),
                      const SizedBox(height: 4),
                      Text(
                        match.awayTeam,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (match.venue != null) ...[
                  Icon(Icons.location_on_outlined,
                      size: 12, color: theme.hintColor),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      match.venue!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (match.dateTime != null) const SizedBox(width: 12),
                ],
                if (match.dateTime != null) ...[
                  Icon(Icons.access_time,
                      size: 12, color: theme.hintColor),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(match.dateTime!),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _teamLogo(String? url) {
    if (url == null || url.isEmpty) {
      return const Icon(Icons.shield_outlined, size: 28, color: Colors.grey);
    }
    return CachedNetworkImage(
      imageUrl: url,
      width: 28,
      height: 28,
      fit: BoxFit.contain,
      errorWidget: (_, __, ___) =>
          const Icon(Icons.shield_outlined, size: 28, color: Colors.grey),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final matchDay = DateTime(d.year, d.month, d.day);
    final time =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    if (matchDay == today) return 'Today $time';
    if (matchDay == today.add(const Duration(days: 1))) {
      return 'Tomorrow $time';
    }
    return '${d.day}/${d.month} $time';
  }
}
