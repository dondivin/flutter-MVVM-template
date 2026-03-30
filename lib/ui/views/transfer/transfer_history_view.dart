import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/components/tween_animation_wrapper.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';
import 'package:fileshare/ui/views/transfer/transfer_history_viewmodel.dart';
import 'package:timeago/timeago.dart' as timeago;

class TransferHistoryView extends StackedView<TransferHistoryViewModel> {
  const TransferHistoryView({super.key});

  @override
  Widget builder(BuildContext context, TransferHistoryViewModel viewModel,
      Widget? child) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: adaptiveBackground(context),
      appBar: _buildAppBar(context, viewModel, theme),
      body: SafeArea(
        child: viewModel.isEmpty
            ? _buildEmpty(theme)
            : _buildHistoryList(viewModel, theme),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context,
      TransferHistoryViewModel viewModel, ThemeData theme) {
    return AppBar(
      backgroundColor: adaptiveBackground(context),
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.iconTheme.color),
        onPressed: () => viewModel.navigationService.back(),
      ),
      title: Text(
        'Transfer History',
        style:
            theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
      actions: [
        if (!viewModel.isEmpty)
          TextButton.icon(
            onPressed: () => _confirmClear(context, viewModel),
            icon: Icon(Icons.delete_outline_rounded,
                color: Colors.red.shade400, size: 18),
            label: Text('Clear All',
                style: TextStyle(color: Colors.red.shade400, fontSize: 13)),
          ),
      ],
    );
  }

  Widget _buildEmpty(ThemeData theme) {
    return Center(
      child: TweenAnimatedWrapper(
        delay: const Duration(milliseconds: 100),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.history_rounded,
                    size: 64,
                    color: theme.hintColor.withValues(alpha: 0.4)),
              ),
              const SizedBox(height: 24),
              Text('No Transfer History',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(
                'Your completed transfers will appear here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.hintColor, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryList(
      TransferHistoryViewModel viewModel, ThemeData theme) {
    final groups = viewModel.groupedHistory;
    final sectionOrder = ['Today', 'Yesterday', 'This Week', 'Older'];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: sectionOrder.length,
      itemBuilder: (context, sectionIndex) {
        final label = sectionOrder[sectionIndex];
        final tasks = groups[label];
        if (tasks == null || tasks.isEmpty) {
          return const SizedBox.shrink();
        }

        return TweenAnimatedWrapper(
          delay: Duration(milliseconds: 100 * (sectionIndex + 1)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                child: Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.hintColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              ...tasks.map((task) => _HistoryTile(task: task)),
            ],
          ),
        );
      },
    );
  }

  void _confirmClear(
      BuildContext context, TransferHistoryViewModel viewModel) {
    showDialog(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: const Text('Clear History'),
          content:
              const Text('Are you sure you want to clear all transfer history?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel',
                  style: TextStyle(color: theme.hintColor)),
            ),
            TextButton(
              onPressed: () {
                viewModel.clearHistory();
                Navigator.of(ctx).pop();
              },
              child: Text('Clear',
                  style: TextStyle(color: Colors.red.shade400)),
            ),
          ],
        );
      },
    );
  }

  @override
  TransferHistoryViewModel viewModelBuilder(BuildContext context) =>
      TransferHistoryViewModel();
}

// ─── History Tile ────────────────────────────────────────────────────────────

class _HistoryTile extends StatelessWidget {
  final TransferTask task;
  const _HistoryTile({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSend = task.direction == TransferDirection.send;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AdaptiveNeu(
        style: NeumorphicStyle(
          depth: 3,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(14)),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSend
                    ? theme.colorScheme.primary.withValues(alpha: 0.1)
                    : const Color(0xFF4CAF50).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSend
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                color: isSend
                    ? theme.colorScheme.primary
                    : const Color(0xFF4CAF50),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.peer.name,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _StatusBadge(status: task.status),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${task.files.length} file${task.files.length == 1 ? '' : 's'}'
                        ' · ${task.formattedTotalBytes}',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.hintColor, fontSize: 11),
                      ),
                      const Spacer(),
                      Text(
                        timeago.format(task.startedAt),
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: theme.hintColor, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Status Badge ────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final TransferStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case TransferStatus.completed:
        color = const Color(0xFF4CAF50);
        label = 'Done';
      case TransferStatus.failed:
        color = Colors.red;
        label = 'Failed';
      case TransferStatus.cancelled:
        color = Colors.orange;
        label = 'Cancelled';
      case TransferStatus.inProgress:
        color = Colors.blue;
        label = 'In Progress';
      case TransferStatus.queued:
        color = Colors.grey;
        label = 'Queued';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }
}
