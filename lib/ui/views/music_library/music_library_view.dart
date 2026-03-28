import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/views/music_library/music_library_viewmodel.dart';

class MusicLibraryView extends StackedView<MusicLibraryViewModel> {
  const MusicLibraryView({super.key});

  @override
  Widget builder(BuildContext context, MusicLibraryViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final neuTheme = NeumorphicTheme.currentTheme(context);

    return Scaffold(
      backgroundColor: neuTheme.baseColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.music_note_rounded, size: 64, color: Colors.purple),
                ),
                const SizedBox(height: 24),
                Text(
                  'Music Player',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  'Listen to your music with background playback, '
                  'playlists, equalizer, and lock screen controls.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Neumorphic(
                  style: NeumorphicStyle(
                    depth: -2,
                    intensity: 0.5,
                    boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Text(
                    'Coming in Phase 4',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  MusicLibraryViewModel viewModelBuilder(BuildContext context) => MusicLibraryViewModel();
}
