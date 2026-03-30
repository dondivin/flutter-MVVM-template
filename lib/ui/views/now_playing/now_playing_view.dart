import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/services/audio_player_service.dart';
import 'package:fileshare/ui/views/now_playing/now_playing_viewmodel.dart';
import 'package:fileshare/ui/views/now_playing/queue_view.dart';

class NowPlayingView extends StackedView<NowPlayingViewModel> {
  const NowPlayingView({super.key});

  @override
  Widget builder(BuildContext context, NowPlayingViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final accent = adaptiveAccent(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              accent.withValues(alpha: 0.15),
              adaptiveBackground(context),
              adaptiveBackground(context),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildDragHandle(context, theme),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      SizedBox(height: size.height * 0.02),
                      _buildAlbumArt(context, size, accent),
                      const SizedBox(height: 32),
                      _buildTrackInfo(viewModel, theme, accent),
                      const SizedBox(height: 28),
                      _buildSeekBar(viewModel, theme, accent),
                      const SizedBox(height: 20),
                      _buildControls(viewModel, theme, accent),
                      const SizedBox(height: 24),
                      _buildActions(context, viewModel, theme, accent),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle(BuildContext context, ThemeData theme) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.hintColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'NOW PLAYING',
              style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
                color: theme.hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumArt(BuildContext context, Size size, Color accent) {
    final artSize = size.width * 0.7;

    return AdaptiveNeu(
      style: NeumorphicStyle(
        depth: 8,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(24)),
      ),
      child: Container(
        width: artSize,
        height: artSize,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.2),
              Colors.purple.withValues(alpha: 0.15),
              Colors.deepPurple.withValues(alpha: 0.25),
            ],
          ),
        ),
        child: Center(
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: 0.8),
                Colors.purple.withValues(alpha: 0.6),
              ],
            ).createShader(bounds),
            child: const Icon(Icons.music_note_rounded, size: 96, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildTrackInfo(NowPlayingViewModel viewModel, ThemeData theme, Color accent) {
    return Column(
      children: [
        Text(
          viewModel.trackTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        if (viewModel.trackExtension.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              viewModel.trackExtension,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSeekBar(NowPlayingViewModel viewModel, ThemeData theme, Color accent) {
    final posMs = viewModel.position.inMilliseconds.toDouble();
    final durMs = viewModel.duration.inMilliseconds.toDouble();
    final clampedValue = durMs > 0 ? posMs.clamp(0.0, durMs) : 0.0;

    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: accent,
            inactiveTrackColor: accent.withValues(alpha: 0.15),
            thumbColor: accent,
            overlayColor: accent.withValues(alpha: 0.1),
          ),
          child: Slider(
            value: clampedValue,
            max: durMs > 0 ? durMs : 1.0,
            onChanged: (val) {
              viewModel.seekTo(Duration(milliseconds: val.toInt()));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                viewModel.formatDuration(viewModel.position),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
              Text(
                viewModel.formatDuration(viewModel.duration),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(NowPlayingViewModel viewModel, ThemeData theme, Color accent) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          onPressed: viewModel.toggleShuffle,
          icon: Icon(
            Icons.shuffle_rounded,
            color: viewModel.shuffleEnabled ? accent : theme.hintColor,
            size: 24,
          ),
        ),
        AdaptiveNeuButton(
          onPressed: viewModel.skipPrevious,
          style: const NeumorphicStyle(
            depth: 4,
            intensity: 0.5,
            boxShape: NeumorphicBoxShape.circle(),
          ),
          padding: const EdgeInsets.all(12),
          child: Icon(Icons.skip_previous_rounded, size: 28, color: theme.iconTheme.color),
        ),
        AdaptiveNeuButton(
          onPressed: viewModel.toggle,
          style: NeumorphicStyle(
            depth: 6,
            intensity: 0.6,
            boxShape: const NeumorphicBoxShape.circle(),
            color: accent,
          ),
          padding: const EdgeInsets.all(18),
          child: Icon(
            viewModel.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            size: 36,
            color: Colors.white,
          ),
        ),
        AdaptiveNeuButton(
          onPressed: viewModel.skipNext,
          style: const NeumorphicStyle(
            depth: 4,
            intensity: 0.5,
            boxShape: NeumorphicBoxShape.circle(),
          ),
          padding: const EdgeInsets.all(12),
          child: Icon(Icons.skip_next_rounded, size: 28, color: theme.iconTheme.color),
        ),
        IconButton(
          onPressed: viewModel.cycleRepeatMode,
          icon: Icon(
            viewModel.repeatMode == RepeatMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            color: viewModel.repeatMode != RepeatMode.off ? accent : theme.hintColor,
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(
    BuildContext context,
    NowPlayingViewModel viewModel,
    ThemeData theme,
    Color accent,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ActionButton(
          icon: viewModel.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          label: 'Favorite',
          color: viewModel.isFavorite ? Colors.redAccent : theme.hintColor,
          onTap: viewModel.toggleFavorite,
        ),
        _ActionButton(
          icon: Icons.speed_rounded,
          label: '${viewModel.speed}x',
          color: viewModel.speed != 1.0 ? accent : theme.hintColor,
          onTap: () => _showSpeedPicker(context, viewModel, theme),
        ),
        _ActionButton(
          icon: Icons.timer_outlined,
          label: viewModel.remainingSleepTime != null
              ? viewModel.formatDuration(viewModel.remainingSleepTime!)
              : 'Sleep',
          color: viewModel.remainingSleepTime != null ? accent : theme.hintColor,
          onTap: () => _showSleepTimerPicker(context, viewModel, theme),
        ),
        _ActionButton(
          icon: Icons.queue_music_rounded,
          label: 'Queue',
          color: theme.hintColor,
          onTap: () => _openQueue(context),
        ),
      ],
    );
  }

  void _showSpeedPicker(BuildContext context, NowPlayingViewModel viewModel, ThemeData theme) {
    final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    showModalBottomSheet(
      context: context,
      backgroundColor: adaptiveBackground(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Playback Speed', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: speeds.map((s) {
                  final isActive = viewModel.speed == s;
                  return ChoiceChip(
                    label: Text('${s}x'),
                    selected: isActive,
                    onSelected: (_) {
                      viewModel.setSpeed(s);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  void _showSleepTimerPicker(BuildContext context, NowPlayingViewModel viewModel, ThemeData theme) {
    final durations = [
      (label: '5 min', dur: const Duration(minutes: 5)),
      (label: '10 min', dur: const Duration(minutes: 10)),
      (label: '15 min', dur: const Duration(minutes: 15)),
      (label: '30 min', dur: const Duration(minutes: 30)),
      (label: '45 min', dur: const Duration(minutes: 45)),
      (label: '1 hour', dur: const Duration(hours: 1)),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: adaptiveBackground(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Sleep Timer', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              ...durations.map((d) => ListTile(
                    title: Text(d.label),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    onTap: () {
                      viewModel.startSleepTimer(d.dur);
                      Navigator.pop(context);
                    },
                  )),
              if (viewModel.remainingSleepTime != null)
                ListTile(
                  title: const Text('Cancel Timer', style: TextStyle(color: Colors.redAccent)),
                  leading: const Icon(Icons.timer_off_rounded, color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onTap: () {
                    viewModel.cancelSleepTimer();
                    Navigator.pop(context);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _openQueue(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const QueueView()),
    );
  }

  @override
  NowPlayingViewModel viewModelBuilder(BuildContext context) => NowPlayingViewModel();
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
