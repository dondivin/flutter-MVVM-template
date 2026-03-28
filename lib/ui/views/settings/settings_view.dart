import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:template_project/ui/common/components/adaptive_button.dart';
import 'package:template_project/ui/common/components/neumorphic_select.dart';
import 'package:template_project/ui/common/components/neumorphic_tab_bar.dart';
import 'package:template_project/ui/common/theme/adaptive_helpers.dart';
import 'package:template_project/ui/common/utils/app_enums.dart';
import 'package:template_project/ui/views/settings/settings_viewmodel.dart';

class SettingsView extends StackedView<SettingsViewModel> {
  const SettingsView({super.key});

  @override
  Widget builder(
      BuildContext context, SettingsViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                'Settings',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: NeumorphicTabBar(
                tabs: const ['General', 'Components'],
                onTabChanged: viewModel.setSettingsTab,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: viewModel.settingsTabIndex == 0
                  ? _GeneralTab(viewModel: viewModel)
                  : _ComponentsTab(viewModel: viewModel),
            ),
          ],
        ),
      ),
    );
  }

  @override
  SettingsViewModel viewModelBuilder(BuildContext context) =>
      SettingsViewModel();
}

// ─── General Tab ─────────────────────────────────────────

class _GeneralTab extends StatelessWidget {
  final SettingsViewModel viewModel;
  const _GeneralTab({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _SectionHeader(title: 'Appearance'),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: viewModel.isDarkMode ? Icons.dark_mode : Icons.light_mode,
          title: 'Dark Mode',
          trailing: Switch(
            value: viewModel.isDarkMode,
            onChanged: (_) => viewModel.toggleTheme(),
            activeColor: theme.primaryColor,
          ),
        ),
        const SizedBox(height: 12),

        // ── Theme Style Selector ──────────────────────────────────────────
        _ThemeStyleSelector(
          current: viewModel.appStyle,
          onChanged: viewModel.setAppStyle,
        ),

        const SizedBox(height: 24),
        _SectionHeader(title: 'Notifications'),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: Icons.notifications_active_outlined,
          title: 'Test Notification',
          subtitle: 'Send a test push notification',
          trailing:
              Icon(Icons.send_rounded, color: theme.hintColor, size: 20),
          onTap: viewModel.sendTestNotification,
        ),

        const SizedBox(height: 24),
        _SectionHeader(title: 'Network'),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: viewModel.isOnline
              ? Icons.wifi_rounded
              : Icons.wifi_off_rounded,
          title: 'Connectivity',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: viewModel.isOnline ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                viewModel.isOnline ? 'Online' : 'Offline',
                style: TextStyle(
                  color: viewModel.isOnline ? Colors.green : Colors.red,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        _SectionHeader(title: 'Data'),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: Icons.delete_outline_rounded,
          title: 'Clear App Data',
          subtitle: 'Remove cached data and preferences',
          trailing:
              Icon(Icons.chevron_right, color: theme.hintColor),
          onTap: viewModel.clearAppData,
        ),

        const SizedBox(height: 24),
        _SectionHeader(title: 'About'),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: Icons.code_rounded,
          title: 'Environment',
          trailing: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              viewModel.environmentName,
              style: TextStyle(
                color: theme.primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _SettingsTile(
          icon: Icons.verified_outlined,
          title: 'Version',
          trailing: Text(
            viewModel.appVersion,
            style: TextStyle(color: theme.hintColor, fontSize: 14),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

// ─── Theme Style Selector widget ──────────────────────────

class _ThemeStyleSelector extends StatelessWidget {
  final AppStyle current;
  final ValueChanged<AppStyle> onChanged;

  const _ThemeStyleSelector({
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNeumorphic = current == AppStyle.neumorphic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'Theme Style',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.hintColor,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _StyleOption(
                label: 'Neumorphic',
                description: 'Soft UI with depth',
                icon: Icons.layers_outlined,
                isSelected: isNeumorphic,
                onTap: () => onChanged(AppStyle.neumorphic),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StyleOption(
                label: 'Default',
                description: 'Material You',
                icon: Icons.palette_outlined,
                isSelected: !isNeumorphic,
                onTap: () => onChanged(AppStyle.material),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StyleOption extends StatelessWidget {
  final String label;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _StyleOption({
    required this.label,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? primary : theme.colorScheme.outline,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected
              ? primary.withOpacity(0.08)
              : theme.colorScheme.surface,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? primary : theme.hintColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? primary : theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.hintColor,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: primary, size: 18),
          ],
        ),
      ),
    );
  }
}

// ─── Components Tab ──────────────────────────────────────

class _ComponentsTab extends StatelessWidget {
  final SettingsViewModel viewModel;
  const _ComponentsTab({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _SectionHeader(title: 'Dropdown / Select'),
        const SizedBox(height: 10),
        NeumorphicSelect(
          label: 'Language (single select)',
          items: viewModel.languages,
          selectedValue: viewModel.selectedLanguage,
          onChanged: viewModel.onLanguageChanged,
          hint: 'Choose a language',
          searchable: true,
        ),
        const SizedBox(height: 16),
        NeumorphicSelect(
          label: 'Categories (multi select)',
          items: viewModel.categories,
          selectedValue: viewModel.selectedCategories,
          onChanged: viewModel.onCategoriesChanged,
          hint: 'Select categories',
          isMultiSelect: true,
          searchable: true,
        ),

        const SizedBox(height: 28),
        _SectionHeader(title: 'Dialogs'),
        const SizedBox(height: 10),
        AdaptiveButton(
          text: 'Show Info Dialog',
          onPressed: viewModel.showInfoDialog,
          backgroundColor: theme.colorScheme.primary,
          prefixIcon:
              const Icon(Icons.info_outline, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 10),
        AdaptiveButton(
          text: 'Show Success Dialog',
          onPressed: viewModel.showSuccessDialog,
          backgroundColor: Colors.green.shade600,
          prefixIcon: const Icon(Icons.check_circle_outline,
              color: Colors.white, size: 20),
        ),
        const SizedBox(height: 10),
        AdaptiveButton(
          text: 'Show Error Dialog',
          onPressed: viewModel.showErrorDialog,
          backgroundColor: Colors.red.shade600,
          prefixIcon:
              const Icon(Icons.error_outline, color: Colors.white, size: 20),
        ),

        const SizedBox(height: 28),
        _SectionHeader(title: 'Bottom Sheets'),
        const SizedBox(height: 10),
        AdaptiveButton(
          text: 'Show Notice Sheet',
          onPressed: viewModel.showNoticeSheet,
          backgroundColor: Colors.orange.shade600,
          prefixIcon: const Icon(Icons.assignment_outlined,
              color: Colors.white, size: 20),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

// ─── Shared Widgets ──────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).hintColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AdaptiveNeu(
      style: NeumorphicStyle(
        depth: 2,
        intensity: 0.6,
        boxShape:
            NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
      ),
      child: _tileContent(theme),
    );
  }

  Widget _tileContent(ThemeData theme) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: theme.primaryColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                          fontSize: 12, color: theme.hintColor),
                    ),
                  ],
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
