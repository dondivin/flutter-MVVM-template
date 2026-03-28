import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';

class FileCategoryCard extends StatelessWidget {
  final FileCategory category;
  final int fileCount;
  final String formattedSize;
  final VoidCallback onTap;

  const FileCategoryCard({
    super.key,
    required this.category,
    required this.fileCount,
    required this.formattedSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NeumorphicButton(
      onPressed: onTap,
      style: NeumorphicStyle(
        depth: 4,
        intensity: 0.6,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(16)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getCategoryColor(category).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getCategoryIcon(category),
              color: _getCategoryColor(category),
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            category.label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '$fileCount files',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formattedSize,
            style: theme.textTheme.bodySmall?.copyWith(
              color: _getCategoryColor(category),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  static IconData _getCategoryIcon(FileCategory category) {
    switch (category) {
      case FileCategory.image:
        return Icons.image_rounded;
      case FileCategory.video:
        return Icons.videocam_rounded;
      case FileCategory.audio:
        return Icons.music_note_rounded;
      case FileCategory.document:
        return Icons.description_rounded;
      case FileCategory.archive:
        return Icons.archive_rounded;
      case FileCategory.other:
        return Icons.insert_drive_file_rounded;
    }
  }

  static Color _getCategoryColor(FileCategory category) {
    switch (category) {
      case FileCategory.image:
        return const Color(0xFF4CAF50);
      case FileCategory.video:
        return const Color(0xFFF44336);
      case FileCategory.audio:
        return const Color(0xFF9C27B0);
      case FileCategory.document:
        return const Color(0xFF2196F3);
      case FileCategory.archive:
        return const Color(0xFFFF9800);
      case FileCategory.other:
        return const Color(0xFF607D8B);
    }
  }
}
