import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/custom_button.dart';
import 'package:template_project/ui/common/components/custom_chip.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';
import 'package:template_project/ui/views/profile/profile_viewmodel.dart';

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
                'Profile',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              CircleAvatar(
                radius: 50,
                backgroundImage: viewModel.userPhotoUrl != null
                    ? NetworkImage(viewModel.userPhotoUrl!)
                    : null,
                child: viewModel.userPhotoUrl == null
                    ? Text(
                        viewModel.userName.isNotEmpty
                            ? viewModel.userName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              Text(
                viewModel.userName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                viewModel.userEmail,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 8),
              CustomChip(
                label: viewModel.userRole.toUpperCase(),
                icon: Icons.verified_user_outlined,
                backgroundColor: theme.primaryColor.withOpacity(0.1),
                textColor: theme.primaryColor,
              ),
              const SizedBox(height: 24),

              // Edit Profile
              AdaptiveNeu(
                style: NeumorphicStyle(
                  depth: 2,
                  intensity: 0.6,
                  boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                ),
                child: InkWell(
                  onTap: viewModel.editProfile,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, color: theme.primaryColor),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Edit Profile', style: TextStyle(fontSize: 16)),
                        ),
                        Icon(Icons.chevron_right, color: theme.hintColor),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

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
                      activeColor: theme.primaryColor,
                    ),
                  ],
                ),
              ),

              // Session Status
              if (viewModel.isSessionActive) ...[
                const SizedBox(height: 12),
                AdaptiveNeu(
                  style: NeumorphicStyle(
                    depth: 2,
                    intensity: 0.6,
                    boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.timer_outlined, color: theme.primaryColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Session', style: TextStyle(fontSize: 16)),
                            const SizedBox(height: 2),
                            Text(
                              'Active',
                              style: TextStyle(fontSize: 12, color: theme.hintColor),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
                    ],
                  ),
                ),
              ],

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

              const SizedBox(height: 32),
              CustomButton(
                text: 'Logout',
                isLoading: viewModel.isBusy,
                onPressed: viewModel.logout,
                backgroundColor: Colors.redAccent,
                prefixIcon: const Icon(Icons.logout, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  ProfileViewModel viewModelBuilder(BuildContext context) => ProfileViewModel();
}
