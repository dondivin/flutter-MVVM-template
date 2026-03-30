import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/now_playing/queue_viewmodel.dart';

class QueueView extends StackedView<QueueViewModel> {
  const QueueView({super.key});

  @override
  Widget builder(BuildContext context, QueueViewModel viewModel, Widget? child) {
    final theme = Theme.of(context);
    final accent = adaptiveAccent(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.iconTheme.color),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Queue',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '${viewModel.queue.length} tracks',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
            ),
          ],
        ),
        actions: [
          if (viewModel.queue.isNotEmpty)
            TextButton(
              onPressed: () async {
                await viewModel.clearQueue();
                if (context.mounted) Navigator.of(context).pop();
              },
              child: Text(
                'Clear All',
                style: TextStyle(color: Colors.redAccent.shade200, fontSize: 13),
              ),
            ),
        ],
      ),
      body: viewModel.queue.isEmpty
          ? _buildEmpty(theme)
          : ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: viewModel.queue.length,
              onReorder: viewModel.moveQueueItem,
              proxyDecorator: (child, index, animation) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) => Material(
                    elevation: 4,
                    color: adaptiveBackground(context),
                    borderRadius: BorderRadius.circular(12),
                    child: child,
                  ),
                  child: child,
                );
              },
              itemBuilder: (context, index) {
                final track = viewModel.queue[index];
                final isCurrent = index == viewModel.currentIndex;

                return Padding(
                  key: ValueKey('${track.path}_$index'),
                  padding: const EdgeInsets.only(bottom: 4),
                  child: AdaptiveNeu(
                    style: NeumorphicStyle(
                      depth: isCurrent ? -2 : 2,
                      intensity: 0.5,
                      boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
                      color: isCurrent ? accent.withValues(alpha: 0.06) : null,
                    ),
                    child: InkWell(
                      onTap: () => viewModel.playFromQueue(index),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 28,
                              child: isCurrent
                                  ? Icon(Icons.equalizer_rounded, color: accent, size: 20)
                                  : Text(
                                      '${index + 1}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.hintColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    viewModel.cleanName(track.name),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                                      color: isCurrent ? accent : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (track.durationMs != null)
                                    Text(
                                      viewModel.formatDuration(track.durationMs),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.hintColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.close_rounded, size: 18, color: theme.hintColor),
                              onPressed: () => viewModel.removeFromQueue(index),
                              visualDensity: VisualDensity.compact,
                            ),
                            ReorderableDragStartListener(
                              index: index,
                              child: Icon(Icons.drag_handle_rounded, color: theme.hintColor, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.queue_music_rounded, size: 64, color: theme.hintColor.withValues(alpha: 0.4)),
          const SizedBox(height: 16),
          Text(
            'Queue is empty',
            style: theme.textTheme.titleMedium?.copyWith(color: theme.hintColor),
          ),
          const SizedBox(height: 8),
          Text(
            'Play some music to build your queue',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }

  @override
  QueueViewModel viewModelBuilder(BuildContext context) => QueueViewModel();
}
