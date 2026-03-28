import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';
import 'package:template_project/ui/common/components/collapse_card.dart';
import 'package:template_project/ui/common/components/custom_chip.dart';
import 'package:template_project/ui/common/components/info_card.dart';
import 'package:template_project/ui/common/components/logo_component.dart';
import 'package:template_project/ui/common/components/neumorphic_bottom_nav.dart';
import 'package:template_project/ui/common/components/skeleton_loader.dart';
import 'package:template_project/ui/common/components/tween_animation_wrapper.dart';
import 'package:template_project/ui/views/home/home_viewmodel.dart';
import 'package:template_project/ui/views/profile/profile_view.dart';
import 'package:template_project/ui/views/settings/settings_view.dart';
import 'package:template_project/ui/views/watch/watch_view.dart';

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key});

  @override
  Widget builder(BuildContext context, HomeViewModel viewModel, Widget? child) {
    return NeumorphicScaffold(
      items: const [
        NeumorphicNavItem(icon: Icons.home_rounded, label: 'Home'),
        NeumorphicNavItem(icon: Icons.live_tv_rounded, label: 'Watch'),
        NeumorphicNavItem(icon: Icons.person_rounded, label: 'Profile'),
        NeumorphicNavItem(icon: Icons.settings_rounded, label: 'Settings'),
      ],
      views: [
        _HomeContent(viewModel: viewModel),
        const WatchView(),
        const ProfileView(),
        const SettingsView(),
      ],
      onTabChanged: viewModel.setCurrentTab,
    );
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();

  @override
  void onViewModelReady(HomeViewModel viewModel) => viewModel.initialise();
}

class _HomeContent extends StatelessWidget {
  final HomeViewModel viewModel;
  const _HomeContent({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: viewModel.isLoadingData
            ? _buildSkeleton()
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TweenAnimatedWrapper(
                      delay: const Duration(milliseconds: 100),
                      child: _buildHeader(theme),
                    ),
                    const SizedBox(height: 20),
                    TweenAnimatedWrapper(
                      delay: const Duration(milliseconds: 200),
                      child: _buildTagSection(theme),
                    ),
                    const SizedBox(height: 20),
                    TweenAnimatedWrapper(
                      delay: const Duration(milliseconds: 300),
                      child: _buildInfoCards(theme),
                    ),
                    const SizedBox(height: 20),
                    TweenAnimatedWrapper(
                      delay: const Duration(milliseconds: 400),
                      child: _buildCollapsibleSection(theme),
                    ),
                    const SizedBox(height: 20),
                    TweenAnimatedWrapper(
                      delay: const Duration(milliseconds: 500),
                      child: _buildQuickActions(theme),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 120, height: 14),
                    SizedBox(height: 8),
                    SkeletonLine(width: 180, height: 20),
                  ],
                ),
              ),
              SizedBox(width: 12),
              SkeletonCircle(size: 44),
            ],
          ),
          SizedBox(height: 24),
          Row(
            children: [
              SkeletonLine(width: 70, height: 28, borderRadius: 14),
              SizedBox(width: 8),
              SkeletonLine(width: 80, height: 28, borderRadius: 14),
              SizedBox(width: 8),
              SkeletonLine(width: 90, height: 28, borderRadius: 14),
            ],
          ),
          SizedBox(height: 24),
          SkeletonCard(height: 140),
          SizedBox(height: 12),
          SkeletonCard(height: 140),
          SizedBox(height: 24),
          SkeletonLine(width: double.infinity, height: 60, borderRadius: 12),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        const LogoComponent(width: 40, height: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${viewModel.userGreeting},',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                viewModel.userName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (viewModel.envLabel.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              viewModel.envLabel,
              style: TextStyle(
                color: Colors.orange.shade800,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(width: 8),
        CircleAvatar(
          radius: 22,
          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
          child: Icon(Icons.person, color: theme.colorScheme.primary),
        ),
      ],
    );
  }

  Widget _buildTagSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tech Stack',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: viewModel.tags
              .map((tag) => CustomChip(
                    label: tag,
                    icon: Icons.code_rounded,
                    onTap: () {},
                    onDeleted: () => viewModel.removeTag(tag),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildInfoCards(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        InfoCard(
          title: 'Project Template',
          subtitle: 'Stacked + Neumorphic',
          description:
              'A production-ready Flutter template with authentication, connectivity, session management, and full UI component library.',
          statusText: 'Active',
          statusColor: Colors.green,
          showTimeago: true,
          timeAgo: DateTime.now().subtract(const Duration(hours: 2)),
          buttonText: 'View Details',
          onPressed: () {},
        ),
        const SizedBox(height: 12),
        InfoCard(
          title: 'Firebase Integration',
          subtitle: 'Auth + Firestore',
          description: 'Email/password and Google sign-in with Firestore user storage.',
          statusText: 'Setup',
          statusColor: Colors.orange,
          date: 'Run flutterfire configure',
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildCollapsibleSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'App Info',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        CollapsibleCard(
          title: 'Architecture Overview',
          subtitle: 'Stacked MVVM pattern',
          initiallyExpanded: true,
          children: [
            Text(
              'This template uses Stacked architecture with reactive ViewModels, '
              'dependency injection via GetIt, and service-based business logic.',
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ),
        const SizedBox(height: 8),
        CollapsibleCard(
          title: 'Available Services',
          subtitle: 'Tap to expand',
          children: [
            _ServiceRow(name: 'Authentication', icon: Icons.lock_outline),
            _ServiceRow(name: 'Connectivity', icon: Icons.wifi_rounded),
            _ServiceRow(name: 'Session', icon: Icons.timer_outlined),
            _ServiceRow(name: 'Notifications', icon: Icons.notifications_outlined),
            _ServiceRow(name: 'Shared Preferences', icon: Icons.storage_rounded),
            _ServiceRow(name: 'Theme', icon: Icons.palette_outlined),
            _ServiceRow(name: 'Logger', icon: Icons.description_outlined),
            _ServiceRow(name: 'Error Handling', icon: Icons.error_outline),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _QuickActionButton(
                icon: Icons.language_rounded,
                label: 'Browser',
                onTap: () => viewModel.openBrowser()),
            const SizedBox(width: 12),
            _QuickActionButton(icon: Icons.add_rounded, label: 'New', onTap: () {}),
            const SizedBox(width: 12),
            _QuickActionButton(icon: Icons.search_rounded, label: 'Search', onTap: () {}),
            const SizedBox(width: 12),
            _QuickActionButton(
                icon: Icons.notifications_rounded, label: 'Alerts', onTap: () {}),
          ],
        ),
      ],
    );
  }
}

class _ServiceRow extends StatelessWidget {
  final String name;
  final IconData icon;
  const _ServiceRow({required this.name, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Text(name, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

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
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: theme.hintColor),
            ),
          ],
        ),
      ),
    );
  }
}
