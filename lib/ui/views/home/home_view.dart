import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/model/firebase_match_model.dart';
import 'package:fileshare/ui/common/model/football_match_model.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/common/components/mini_player.dart';
import 'package:fileshare/ui/common/components/neumorphic_bottom_nav.dart';
import 'package:fileshare/ui/common/components/tween_animation_wrapper.dart';
import 'package:fileshare/ui/views/files/file_browser_view.dart';
import 'package:fileshare/ui/views/home/home_viewmodel.dart';
import 'package:fileshare/ui/views/music_library/music_library_view.dart';
import 'package:fileshare/ui/views/profile/profile_view.dart';
import 'package:fileshare/ui/views/video_library/video_library_view.dart';
import 'package:fileshare/ui/views/watch/watch_view.dart';
import 'package:timeago/timeago.dart' as timeago;

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key});

  @override
  Widget builder(BuildContext context, HomeViewModel viewModel, Widget? child) {
    return Column(
      children: [
        Expanded(
          child: NeumorphicScaffold(
            items: const [
              NeumorphicNavItem(icon: Icons.home_rounded, label: 'Home'),
              NeumorphicNavItem(icon: Icons.folder_rounded, label: 'Files'),
              NeumorphicNavItem(icon: Icons.videocam_rounded, label: 'Video'),
              NeumorphicNavItem(icon: Icons.music_note_rounded, label: 'Music'),
              NeumorphicNavItem(icon: Icons.live_tv_rounded, label: 'Watch'),
              NeumorphicNavItem(icon: Icons.person_rounded, label: 'Me'),
            ],
            views: [
              _Dashboard(viewModel: viewModel),
              const FileBrowserView(),
              const VideoLibraryView(),
              const MusicLibraryView(),
              const WatchView(),
              const ProfileView(),
            ],
            onTabChanged: viewModel.setCurrentTab,
          ),
        ),
        const MiniPlayer(),
      ],
    );
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();

  @override
  void onViewModelReady(HomeViewModel viewModel) => viewModel.initialise();
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Dashboard (Tab 0)
// ═══════════════════════════════════════════════════════════════════════════════

class _Dashboard extends StatelessWidget {
  final HomeViewModel viewModel;
  const _Dashboard({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 20, bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TweenAnimatedWrapper(
                  delay: const Duration(milliseconds: 100),
                  child: _buildHeader(theme),
                ),
              ),
              const SizedBox(height: 20),

              // Matches Carousel
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 200),
                child: _MatchesSection(viewModel: viewModel),
              ),
              const SizedBox(height: 24),

              // Send / Receive
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TweenAnimatedWrapper(
                  delay: const Duration(milliseconds: 300),
                  child: _TransferSection(viewModel: viewModel),
                ),
              ),
              const SizedBox(height: 24),

              // Now Playing (only if music is active)
              if (viewModel.currentTrack != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TweenAnimatedWrapper(
                    delay: const Duration(milliseconds: 350),
                    child: _NowPlayingCard(viewModel: viewModel),
                  ),
                ),
              if (viewModel.currentTrack != null) const SizedBox(height: 24),

              // Videos
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 400),
                child: _VideosSection(viewModel: viewModel),
              ),
              const SizedBox(height: 24),

              // Music
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 500),
                child: _MusicSection(viewModel: viewModel),
              ),
              const SizedBox(height: 24),

              // Quick Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TweenAnimatedWrapper(
                  delay: const Duration(milliseconds: 600),
                  child: _QuickActions(viewModel: viewModel),
                ),
              ),
              const SizedBox(height: 24),

              // Recent Transfers
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 700),
                child: _TransfersSection(viewModel: viewModel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.share_rounded, color: theme.colorScheme.primary, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${viewModel.greeting},',
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor),
              ),
              const SizedBox(height: 2),
              Text(
                viewModel.deviceName,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(Icons.settings_rounded, color: theme.hintColor),
          onPressed: viewModel.openSettings,
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Section Header
// ═══════════════════════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeMore;

  const _SectionHeader({required this.title, this.onSeeMore});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const Spacer(),
          if (onSeeMore != null)
            GestureDetector(
              onTap: onSeeMore,
              child: Text(
                'See More',
                style: TextStyle(color: theme.colorScheme.primary, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Matches Carousel (Firebase first, then API)
// ═══════════════════════════════════════════════════════════════════════════════

class _MatchesSection extends StatefulWidget {
  final HomeViewModel viewModel;
  const _MatchesSection({required this.viewModel});

  @override
  State<_MatchesSection> createState() => _MatchesSectionState();
}

class _MatchesSectionState extends State<_MatchesSection> {
  late final PageController _pageController;
  Timer? _autoSlide;
  int _currentPage = 0;
  bool _userInteracting = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlide?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _autoSlide?.cancel();
    _autoSlide = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_userInteracting) return;
      final total = _totalCount;
      if (total == 0) return;
      _currentPage = (_currentPage + 1) % total;
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  int get _totalCount =>
      widget.viewModel.firebaseMatches.length + widget.viewModel.apiMatches.length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fbMatches = widget.viewModel.firebaseMatches;
    final apiMatches = widget.viewModel.apiMatches;
    final total = fbMatches.length + apiMatches.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Matches',
          onSeeMore: widget.viewModel.switchToMatchesTab,
        ),
        const SizedBox(height: 12),
        if (widget.viewModel.isMatchesLoading)
          const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (total == 0)
          _buildEmptyCard(theme, Icons.sports_soccer, 'No matches available')
        else ...[
          SizedBox(
            height: 190,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollStartNotification) {
                  _userInteracting = true;
                } else if (notification is ScrollEndNotification) {
                  _userInteracting = false;
                }
                return false;
              },
              child: PageView.builder(
                controller: _pageController,
                itemCount: total,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  if (index < fbMatches.length) {
                    return _FirebaseMatchCard(
                      match: fbMatches[index],
                      serverNow: widget.viewModel.serverNow,
                      onTap: () => widget.viewModel.openFirebaseMatchInBrowser(fbMatches[index]),
                    );
                  }
                  final apiIndex = index - fbMatches.length;
                  return _ApiMatchCard(
                    match: apiMatches[apiIndex],
                    onTap: () => widget.viewModel.openApiMatchInBrowser(apiMatches[apiIndex]),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Dot indicators
          if (total > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                total > 10 ? 10 : total,
                (i) => Container(
                  width: _currentPage == i ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? theme.colorScheme.primary
                        : theme.hintColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildEmptyCard(ThemeData theme, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: -2,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
        ),
        padding: const EdgeInsets.all(24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: theme.hintColor.withValues(alpha: 0.5)),
            const SizedBox(width: 12),
            Text(text, style: TextStyle(color: theme.hintColor)),
          ],
        ),
      ),
    );
  }
}

// ── Firebase Match Card ──

class _FirebaseMatchCard extends StatelessWidget {
  final FirebaseMatch match;
  final DateTime serverNow;
  final VoidCallback onTap;

  const _FirebaseMatchCard({
    required this.match,
    required this.serverNow,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = match.computeStatus(serverNow);
    final isLive = status == FootballMatchStatus.live;
    final isScheduled = status == FootballMatchStatus.scheduled;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: AdaptiveNeu(
          style: NeumorphicStyle(
            depth: 4,
            intensity: 0.6,
            boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
            border: isLive
                ? NeumorphicBorder(color: Colors.red.withValues(alpha: 0.4), width: 1.5)
                : const NeumorphicBorder.none(),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      match.leagueName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _buildStatusBadge(theme, status),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _teamColumn(theme, match.homeTeam, match.homeLogoUrl)),
                  Container(
                    constraints: const BoxConstraints(minWidth: 70),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isLive
                          ? Colors.red.withValues(alpha: 0.1)
                          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      match.computeScoreText(serverNow),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isLive ? Colors.red : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(child: _teamColumn(theme, match.awayTeam, match.awayLogoUrl)),
                ],
              ),
              const SizedBox(height: 10),
              if (isScheduled)
                Center(
                  child: Text(
                    _countdownText(match.computeCountdown(serverNow)),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (match.venue != null && !isScheduled)
                _venueRow(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ThemeData theme, FootballMatchStatus status) {
    if (status == FootballMatchStatus.live) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(
              match.computeMinute(serverNow) ?? 'LIVE',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
    }
    if (status == FootballMatchStatus.finished) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: theme.hintColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text('FT', style: TextStyle(color: theme.hintColor, fontSize: 10, fontWeight: FontWeight.w700)),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _teamColumn(ThemeData theme, String name, String? logoUrl) {
    return Column(
      children: [
        _teamLogo(logoUrl),
        const SizedBox(height: 4),
        Text(
          name,
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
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
      errorWidget: (_, __, ___) => const Icon(Icons.shield_outlined, size: 28, color: Colors.grey),
    );
  }

  Widget _venueRow(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.location_on_outlined, size: 12, color: theme.hintColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            match.venue!,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _countdownText(Duration? d) {
    if (d == null) return '';
    if (d.inDays > 0) return 'Starts in ${d.inDays}d ${d.inHours.remainder(24)}h';
    if (d.inHours > 0) return 'Starts in ${d.inHours}h ${d.inMinutes.remainder(60)}m';
    return 'Starts in ${d.inMinutes}m';
  }
}

// ── API Match Card ──

class _ApiMatchCard extends StatelessWidget {
  final FootballMatchModel match;
  final VoidCallback onTap;

  const _ApiMatchCard({required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLive = match.status == FootballMatchStatus.live;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: AdaptiveNeu(
          style: NeumorphicStyle(
            depth: 4,
            intensity: 0.6,
            boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
            border: isLive
                ? NeumorphicBorder(color: Colors.red.withValues(alpha: 0.4), width: 1.5)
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
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (isLive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 5, height: 5, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text(match.minute ?? 'LIVE', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    )
                  else if (match.status == FootballMatchStatus.finished)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: theme.hintColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('FT', style: TextStyle(color: theme.hintColor, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _teamLogo(match.homeLogoUrl),
                        const SizedBox(height: 4),
                        Text(match.homeTeam, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  Container(
                    constraints: const BoxConstraints(minWidth: 70),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isLive
                          ? Colors.red.withValues(alpha: 0.1)
                          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      match.scoreText,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: isLive ? Colors.red : null),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        _teamLogo(match.awayLogoUrl),
                        const SizedBox(height: 4),
                        Text(match.awayTeam, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (match.dateTime != null)
                Center(
                  child: Text(
                    _formatDate(match.dateTime!),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, fontSize: 11),
                  ),
                ),
            ],
          ),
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
      errorWidget: (_, __, ___) => const Icon(Icons.shield_outlined, size: 28, color: Colors.grey),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final matchDay = DateTime(d.year, d.month, d.day);
    final time = '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    if (matchDay == today) return 'Today $time';
    if (matchDay == today.add(const Duration(days: 1))) return 'Tomorrow $time';
    return '${d.day}/${d.month} $time';
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Transfer (Send / Receive) Section
// ═══════════════════════════════════════════════════════════════════════════════

class _TransferSection extends StatelessWidget {
  final HomeViewModel viewModel;
  const _TransferSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.upload_rounded,
            label: 'Send',
            subtitle: 'Share files',
            color: theme.colorScheme.primary,
            onTap: viewModel.startSending,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _ActionCard(
            icon: Icons.download_rounded,
            label: 'Receive',
            subtitle: 'Get files',
            color: const Color(0xFF4CAF50),
            onTap: viewModel.startReceiving,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AdaptiveNeuButton(
      onPressed: onTap,
      style: NeumorphicStyle(
        depth: 5,
        intensity: 0.65,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Now Playing Card
// ═══════════════════════════════════════════════════════════════════════════════

class _NowPlayingCard extends StatelessWidget {
  final HomeViewModel viewModel;
  const _NowPlayingCard({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final track = viewModel.currentTrack!;

    return GestureDetector(
      onTap: viewModel.openNowPlaying,
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: 4,
          intensity: 0.6,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
          border: NeumorphicBorder(color: theme.colorScheme.primary.withValues(alpha: 0.3), width: 1),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.music_note_rounded, color: theme.colorScheme.primary, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.name,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: viewModel.musicDuration.inMilliseconds > 0
                          ? (viewModel.musicPosition.inMilliseconds / viewModel.musicDuration.inMilliseconds).clamp(0.0, 1.0)
                          : 0,
                      minHeight: 3,
                      backgroundColor: theme.hintColor.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: viewModel.toggleMusic,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  viewModel.isMusicPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Videos Section (horizontal carousel)
// ═══════════════════════════════════════════════════════════════════════════════

class _VideosSection extends StatelessWidget {
  final HomeViewModel viewModel;
  const _VideosSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final videos = viewModel.recentVideos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Videos', onSeeMore: viewModel.switchToVideoTab),
        const SizedBox(height: 12),
        if (videos.isEmpty)
          const _EmptyPreview(icon: Icons.videocam_off_rounded, text: 'No videos found')
        else
          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: videos.length,
              itemBuilder: (context, index) {
                final video = videos[index];
                return GestureDetector(
                  onTap: () => viewModel.playVideo(video),
                  child: Container(
                    width: 140,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: AdaptiveNeu(
                      style: NeumorphicStyle(
                        depth: 3,
                        intensity: 0.55,
                        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 90,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.08),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                            ),
                            child: Center(
                              child: Icon(Icons.play_circle_fill_rounded, size: 40, color: theme.colorScheme.primary.withValues(alpha: 0.6)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.name,
                                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  video.formattedSize,
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Music Section (horizontal carousel)
// ═══════════════════════════════════════════════════════════════════════════════

class _MusicSection extends StatelessWidget {
  final HomeViewModel viewModel;
  const _MusicSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final songs = viewModel.recentMusic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Music', onSeeMore: viewModel.switchToMusicTab),
        const SizedBox(height: 12),
        if (songs.isEmpty)
          const _EmptyPreview(icon: Icons.music_off_rounded, text: 'No music found')
        else
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
                return GestureDetector(
                  onTap: () => viewModel.playTrack(song, songs),
                  child: Container(
                    width: 120,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: AdaptiveNeu(
                      style: NeumorphicStyle(
                        depth: 3,
                        intensity: 0.55,
                        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.music_note_rounded, color: theme.colorScheme.primary, size: 24),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            song.name,
                            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Quick Actions
// ═══════════════════════════════════════════════════════════════════════════════

class _QuickActions extends StatelessWidget {
  final HomeViewModel viewModel;
  const _QuickActions({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Row(
          children: [
            _QuickBtn(icon: Icons.qr_code_scanner_rounded, label: 'QR', onTap: () {}),
            const SizedBox(width: 10),
            _QuickBtn(icon: Icons.language_rounded, label: 'Browser', onTap: () => viewModel.openBrowser()),
            const SizedBox(width: 10),
            _QuickBtn(icon: Icons.settings_rounded, label: 'Settings', onTap: viewModel.openSettings),
            const SizedBox(width: 10),
            _QuickBtn(icon: Icons.history_rounded, label: 'History', onTap: viewModel.openTransferHistory),
          ],
        ),
      ],
    );
  }
}

class _QuickBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: AdaptiveNeuButton(
        onPressed: onTap,
        style: NeumorphicStyle(
          depth: 3,
          intensity: 0.6,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 22),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 10, color: theme.hintColor)),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Recent Transfers Section (horizontal carousel)
// ═══════════════════════════════════════════════════════════════════════════════

class _TransfersSection extends StatelessWidget {
  final HomeViewModel viewModel;
  const _TransfersSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transfers = viewModel.recentTransfers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Recent Transfers', onSeeMore: viewModel.openTransferHistory),
        const SizedBox(height: 12),
        if (transfers.isEmpty)
          const _EmptyPreview(icon: Icons.swap_horiz_rounded, text: 'No transfers yet')
        else
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: transfers.length,
              itemBuilder: (context, index) {
                final task = transfers[index];
                return GestureDetector(
                  onTap: viewModel.openTransferHistory,
                  child: Container(
                    width: 180,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: AdaptiveNeu(
                      style: NeumorphicStyle(
                        depth: 3,
                        intensity: 0.55,
                        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                task.direction == TransferDirection.send
                                    ? Icons.upload_rounded
                                    : Icons.download_rounded,
                                size: 18,
                                color: task.direction == TransferDirection.send
                                    ? theme.colorScheme.primary
                                    : const Color(0xFF4CAF50),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  task.peer.name,
                                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${task.files.length} file${task.files.length == 1 ? '' : 's'}',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Icon(
                                task.status == TransferStatus.completed
                                    ? Icons.check_circle
                                    : task.status == TransferStatus.failed
                                        ? Icons.error
                                        : Icons.pending,
                                size: 14,
                                color: task.status == TransferStatus.completed
                                    ? Colors.green
                                    : task.status == TransferStatus.failed
                                        ? Colors.red
                                        : theme.hintColor,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  timeago.format(task.startedAt),
                                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: theme.hintColor),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Empty Preview Placeholder
// ═══════════════════════════════════════════════════════════════════════════════

class _EmptyPreview extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyPreview({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: -2,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: theme.hintColor.withValues(alpha: 0.5)),
            const SizedBox(width: 10),
            Text(text, style: TextStyle(color: theme.hintColor, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
