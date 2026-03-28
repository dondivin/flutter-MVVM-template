import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';

class StorageUsageBar extends StatelessWidget {
  final StorageInfo? storageInfo;
  final bool compact;

  const StorageUsageBar({
    super.key,
    required this.storageInfo,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neuTheme = NeumorphicTheme.currentTheme(context);
    final info = storageInfo;

    if (info == null) {
      return Neumorphic(
        style: NeumorphicStyle(
          depth: -2,
          intensity: 0.6,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
          color: neuTheme.baseColor,
        ),
        padding: EdgeInsets.all(compact ? 12 : 16),
        child: Row(
          children: [
            Icon(Icons.storage_rounded, color: theme.colorScheme.primary, size: 20),
            const SizedBox(width: 12),
            Text('Storage info unavailable', style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }

    final usedPct = info.usedPercentage;
    final color = usedPct > 0.9
        ? Colors.red
        : usedPct > 0.7
            ? Colors.orange
            : theme.colorScheme.primary;

    return Neumorphic(
      style: NeumorphicStyle(
        depth: -2,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
        color: neuTheme.baseColor,
      ),
      padding: EdgeInsets.all(compact ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.storage_rounded, color: color, size: compact ? 18 : 22),
              const SizedBox(width: 10),
              Expanded(
                child: compact
                    ? Text(
                        '${info.formattedUsed} / ${info.formattedTotal}',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Device Storage',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${info.formattedUsed} used of ${info.formattedTotal}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.hintColor,
                            ),
                          ),
                        ],
                      ),
              ),
              Text(
                '${(usedPct * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: usedPct,
              backgroundColor: theme.colorScheme.outline.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: compact ? 4 : 6,
            ),
          ),
          if (!compact) ...[
            const SizedBox(height: 8),
            Text(
              '${info.formattedFree} free',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
            ),
          ],
        ],
      ),
    );
  }
}
