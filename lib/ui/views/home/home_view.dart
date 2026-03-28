import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/components/neumorphic_bottom_nav.dart';
import 'package:fileshare/ui/common/components/tween_animation_wrapper.dart';
import 'package:fileshare/ui/views/files/file_browser_view.dart';
import 'package:fileshare/ui/views/home/home_viewmodel.dart';
import 'package:fileshare/ui/views/music_library/music_library_view.dart';
import 'package:fileshare/ui/views/profile/profile_view.dart';
import 'package:fileshare/ui/views/video_library/video_library_view.dart';

class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key});

  @override
  Widget builder(BuildContext context, HomeViewModel viewModel, Widget? child) {
    return NeumorphicScaffold(
      items: const [
        NeumorphicNavItem(icon: Icons.swap_horiz_rounded, label: 'Transfer'),
        NeumorphicNavItem(icon: Icons.folder_rounded, label: 'Files'),
        NeumorphicNavItem(icon: Icons.videocam_rounded, label: 'Video'),
        NeumorphicNavItem(icon: Icons.music_note_rounded, label: 'Music'),
        NeumorphicNavItem(icon: Icons.person_rounded, label: 'Me'),
      ],
      views: [
        _TransferHub(viewModel: viewModel),
        const FileBrowserView(),
        const VideoLibraryView(),
        const MusicLibraryView(),
        const ProfileView(),
      ],
      onTabChanged: viewModel.setCurrentTab,
    );
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) => HomeViewModel();

  @override
  void onViewModelReady(HomeViewModel viewModel) => viewModel.initialise();
}

class _TransferHub extends StatelessWidget {
  final HomeViewModel viewModel;
  const _TransferHub({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neuTheme = NeumorphicTheme.currentTheme(context);

    return Scaffold(
      backgroundColor: neuTheme.baseColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 100),
                child: _buildHeader(theme),
              ),
              const SizedBox(height: 24),
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 200),
                child: _buildTransferButtons(theme),
              ),
              const SizedBox(height: 28),
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 300),
                child: _buildQuickActions(theme),
              ),
              const SizedBox(height: 28),
              TweenAnimatedWrapper(
                delay: const Duration(milliseconds: 400),
                child: _buildRecentTransfers(theme),
              ),
              const SizedBox(height: 24),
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
                '${viewModel.userGreeting},',
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor),
              ),
              const SizedBox(height: 2),
              Text(
                viewModel.userName,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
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
              style: TextStyle(color: Colors.orange.shade800, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }

  Widget _buildTransferButtons(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _TransferButton(
            icon: Icons.upload_rounded,
            label: 'Send',
            subtitle: 'Share files',
            color: theme.colorScheme.primary,
            onTap: () {
              // Will navigate to device discovery in send mode
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _TransferButton(
            icon: Icons.download_rounded,
            label: 'Receive',
            subtitle: 'Get files',
            color: const Color(0xFF4CAF50),
            onTap: () {
              // Will navigate to device discovery in receive mode
            },
          ),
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
              icon: Icons.qr_code_scanner_rounded,
              label: 'QR Scan',
              onTap: () {},
            ),
            const SizedBox(width: 12),
            _QuickActionButton(
              icon: Icons.language_rounded,
              label: 'Browser',
              onTap: () => viewModel.openBrowser(),
            ),
            const SizedBox(width: 12),
            _QuickActionButton(
              icon: Icons.cloud_upload_rounded,
              label: 'Cloud',
              onTap: () {},
            ),
            const SizedBox(width: 12),
            _QuickActionButton(
              icon: Icons.history_rounded,
              label: 'History',
              onTap: () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentTransfers(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Recent Transfers',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              child: Text('See All', style: TextStyle(color: theme.colorScheme.primary, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Neumorphic(
          style: NeumorphicStyle(
            depth: -2,
            intensity: 0.5,
            boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.swap_horiz_rounded, size: 48, color: theme.hintColor.withValues(alpha: 0.4)),
              const SizedBox(height: 12),
              Text(
                'No transfers yet',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap Send or Receive to start sharing files',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TransferButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _TransferButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicButton(
      onPressed: onTap,
      style: NeumorphicStyle(
        depth: 5,
        intensity: 0.65,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).hintColor,
            ),
          ),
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
      child: NeumorphicButton(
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
            Text(label, style: TextStyle(fontSize: 11, color: theme.hintColor)),
          ],
        ),
      ),
    );
  }
}
