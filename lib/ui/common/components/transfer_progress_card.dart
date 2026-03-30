import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/common/theme/adaptive_helpers.dart';

class TransferProgressCard extends StatelessWidget {
  final TransferTask task;
  final VoidCallback? onCancel;

  const TransferProgressCard({
    super.key,
    required this.task,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentFile = task.currentFileIndex < task.files.length
        ? task.files[task.currentFileIndex]
        : null;

    return AdaptiveNeu(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _directionIcon(theme),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentFile?.name ?? 'Transferring...',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _peerLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (task.status == TransferStatus.inProgress && onCancel != null)
                _cancelButton(theme),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: task.progress,
              minHeight: 6,
              backgroundColor:
                  theme.colorScheme.primary.withValues(alpha: 0.12),
              color: _progressColor(theme),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                task.formattedProgress,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _progressColor(theme),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${task.formattedBytesTransferred} / ${task.formattedTotalBytes}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              if (task.status == TransferStatus.inProgress) ...[
                Icon(Icons.speed_rounded, size: 13, color: theme.hintColor),
                const SizedBox(width: 3),
                Text(
                  task.formattedSpeed,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.timer_outlined, size: 13, color: theme.hintColor),
                const SizedBox(width: 3),
                Text(
                  task.formattedEta,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                    fontSize: 11,
                  ),
                ),
              ],
              if (task.status == TransferStatus.completed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_rounded,
                        size: 14, color: Colors.green),
                    const SizedBox(width: 4),
                    Text(
                      'Complete',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              if (task.status == TransferStatus.failed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_rounded,
                        size: 14, color: Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      'Failed',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (task.files.length > 1) ...[
            const SizedBox(height: 6),
            Text(
              'File ${task.currentFileIndex + 1} of ${task.files.length}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.hintColor,
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _directionIcon(ThemeData theme) {
    final isSending = task.direction == TransferDirection.send;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: (isSending ? Colors.blue : Colors.green).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        isSending ? Icons.upload_rounded : Icons.download_rounded,
        color: isSending ? Colors.blue : Colors.green,
        size: 22,
      ),
    );
  }

  Widget _cancelButton(ThemeData theme) {
    return InkWell(
      onTap: onCancel,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.close_rounded, size: 18, color: Colors.red.shade600),
      ),
    );
  }

  String get _peerLabel {
    final dir = task.direction == TransferDirection.send ? 'To' : 'From';
    return '$dir ${task.peer.name}';
  }

  Color _progressColor(ThemeData theme) {
    switch (task.status) {
      case TransferStatus.completed:
        return Colors.green;
      case TransferStatus.failed:
        return Colors.red;
      case TransferStatus.cancelled:
        return theme.hintColor;
      default:
        return theme.colorScheme.primary;
    }
  }
}
