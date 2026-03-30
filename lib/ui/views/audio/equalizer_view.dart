import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/audio/equalizer_viewmodel.dart';

class EqualizerView extends StackedView<EqualizerViewModel> {
  const EqualizerView({super.key});

  @override
  Widget builder(BuildContext context, EqualizerViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final accent = adaptiveAccent(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context, theme, accent, viewModel),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    _buildEqSliders(viewModel, theme, accent),
                    const SizedBox(height: 32),
                    _buildPresets(viewModel, theme, accent),
                    const SizedBox(height: 24),
                    _buildInfoBanner(theme),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(
    BuildContext context,
    ThemeData theme,
    Color accent,
    EqualizerViewModel viewModel,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Text(
            'Equalizer',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          _EnableToggle(
            enabled: viewModel.enabled,
            accent: accent,
            onTap: viewModel.toggleEnabled,
          ),
        ],
      ),
    );
  }

  Widget _buildEqSliders(EqualizerViewModel viewModel, ThemeData theme, Color accent) {
    final sliderColor = viewModel.enabled ? accent : theme.hintColor.withValues(alpha: 0.4);

    return AdaptiveNeu(
      style: NeumorphicStyle(
        depth: -3,
        intensity: 0.5,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      child: SizedBox(
        height: 260,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(5, (i) {
            return Expanded(
              child: _BandSlider(
                label: EqualizerViewModel.bandLabels[i],
                value: viewModel.bands[i],
                color: sliderColor,
                enabled: viewModel.enabled,
                theme: theme,
                onChanged: (v) => viewModel.setBand(i, v),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPresets(EqualizerViewModel viewModel, ThemeData theme, Color accent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Presets',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            if (viewModel.activePreset == 'Custom')
              TextButton(
                onPressed: viewModel.resetToFlat,
                child: Text('Reset', style: TextStyle(color: accent)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: EqualizerViewModel.presets.map((preset) {
            final isActive = viewModel.activePreset == preset.name;
            return _PresetChip(
              label: preset.name,
              isActive: isActive,
              accent: accent,
              theme: theme,
              onTap: viewModel.enabled ? () => viewModel.selectPreset(preset) : null,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInfoBanner(ThemeData theme) {
    return AdaptiveNeu(
      style: NeumorphicStyle(
        depth: -2,
        intensity: 0.4,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: theme.hintColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Visual EQ — actual audio processing requires a native audio effects package. Settings are saved for future integration.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  EqualizerViewModel viewModelBuilder(BuildContext context) => EqualizerViewModel();

  @override
  void onViewModelReady(EqualizerViewModel viewModel) => viewModel.init();
}

class _EnableToggle extends StatelessWidget {
  final bool enabled;
  final Color accent;
  final VoidCallback onTap;

  const _EnableToggle({
    required this.enabled,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: enabled ? accent.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled ? accent : Theme.of(context).hintColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              enabled ? Icons.equalizer_rounded : Icons.graphic_eq_rounded,
              color: enabled ? accent : Theme.of(context).hintColor,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              enabled ? 'ON' : 'OFF',
              style: TextStyle(
                color: enabled ? accent : Theme.of(context).hintColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BandSlider extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool enabled;
  final ThemeData theme;
  final ValueChanged<double> onChanged;

  const _BandSlider({
    required this.label,
    required this.value,
    required this.color,
    required this.enabled,
    required this.theme,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _formatDb(value),
          style: theme.textTheme.labelSmall?.copyWith(
            color: enabled ? color : theme.hintColor.withValues(alpha: 0.5),
            fontWeight: FontWeight.w600,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: color,
                inactiveTrackColor: color.withValues(alpha: 0.15),
                thumbColor: color,
                overlayColor: color.withValues(alpha: 0.1),
                disabledActiveTrackColor: theme.hintColor.withValues(alpha: 0.2),
                disabledInactiveTrackColor: theme.hintColor.withValues(alpha: 0.1),
                disabledThumbColor: theme.hintColor.withValues(alpha: 0.3),
              ),
              child: Slider(
                value: value,
                min: -10,
                max: 10,
                onChanged: enabled ? onChanged : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.hintColor,
            fontWeight: FontWeight.w500,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  String _formatDb(double db) {
    if (db == 0) return '0';
    return '${db > 0 ? '+' : ''}${db.toStringAsFixed(0)}';
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color accent;
  final ThemeData theme;
  final VoidCallback? onTap;

  const _PresetChip({
    required this.label,
    required this.isActive,
    required this.accent,
    required this.theme,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AdaptiveNeuButton(
      onPressed: onTap,
      style: NeumorphicStyle(
        depth: isActive ? -3 : 3,
        intensity: 0.5,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
        color: isActive ? accent.withValues(alpha: 0.12) : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? accent : theme.hintColor,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          fontSize: 13,
        ),
      ),
    );
  }
}
