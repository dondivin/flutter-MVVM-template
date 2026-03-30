import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/profile/profile_viewmodel.dart';

class ProfileView extends StackedView<ProfileViewModel> {
  const ProfileView({super.key});

  @override
  Widget builder(BuildContext context, ProfileViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Text(
                'My Device',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'This is how others see you',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
              ),
              const SizedBox(height: 28),

              // Device avatar + name card
              AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 4,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                      child: Text(
                        viewModel.deviceInitial,
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      viewModel.deviceName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${viewModel.devicePlatform} • ${viewModel.deviceVersion}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Edit device name
              AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 2,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                ),
                child: InkWell(
                  onTap: () => _showEditNameDialog(context, viewModel),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, color: theme.primaryColor),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Change Device Name', style: TextStyle(fontSize: 16)),
                        ),
                        Icon(Icons.chevron_right, color: theme.hintColor),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Transfer statistics
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Transfer Stats',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.swap_horiz_rounded,
                      label: 'Total',
                      value: '${viewModel.totalTransfers}',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.upload_rounded,
                      label: 'Sent',
                      value: '${viewModel.totalSent}',
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.download_rounded,
                      label: 'Received',
                      value: '${viewModel.totalReceived}',
                      color: const Color(0xFF4CAF50),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.check_circle_outline,
                      label: 'Successful',
                      value: '${viewModel.successfulTransfers}',
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.data_usage_rounded,
                      label: 'Data',
                      value: viewModel.totalDataTransferred,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Dark Mode Toggle
              AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 2,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          viewModel.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                          color: theme.primaryColor,
                        ),
                        const SizedBox(width: 12),
                        const Text('Dark Mode', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    Switch(
                      value: viewModel.isDarkMode,
                      onChanged: (_) => viewModel.toggleTheme(),
                      activeThumbColor: theme.primaryColor,
                    ),
                  ],
                ),
              ),

              // Offline Banner
              if (!viewModel.isOnline) ...[
                const SizedBox(height: 12),
                AdaptiveNeu(
                  style: NeumorphicStyle(
                    depth: -2,
                    intensity: 0.5,
                    color: Colors.orange.shade50,
                    boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.wifi_off, color: Colors.orange.shade700),
                      const SizedBox(width: 12),
                      Text(
                        'You are offline',
                        style: TextStyle(color: Colors.orange.shade800),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Clear history button
              if (viewModel.totalTransfers > 0)
                TextButton.icon(
                  onPressed: viewModel.clearTransferHistory,
                  icon: Icon(Icons.delete_outline, color: Colors.redAccent.shade200, size: 20),
                  label: Text(
                    'Clear Transfer History',
                    style: TextStyle(color: Colors.redAccent.shade200),
                  ),
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, ProfileViewModel viewModel) {
    final controller = TextEditingController(text: viewModel.deviceName);
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Device Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter device name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (val) {
            viewModel.editDeviceName(val);
            Navigator.of(ctx).pop();
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel', style: TextStyle(color: theme.hintColor)),
          ),
          TextButton(
            onPressed: () {
              viewModel.editDeviceName(controller.text);
              Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  ProfileViewModel viewModelBuilder(BuildContext context) => ProfileViewModel();

  @override
  void onViewModelReady(ProfileViewModel viewModel) => viewModel.init();
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AdaptiveNeu(
      style: NeumorphicStyle(
        depth: 3,
        intensity: 0.55,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
          ),
        ],
      ),
    );
  }
}
