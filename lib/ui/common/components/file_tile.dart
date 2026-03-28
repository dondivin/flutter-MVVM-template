import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:timeago/timeago.dart' as timeago;

class FileTile extends StatelessWidget {
  final FileItem file;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selectable;
  final VoidCallback? onSelect;

  const FileTile({
    super.key,
    required this.file,
    this.onTap,
    this.onLongPress,
    this.selectable = false,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neuTheme = NeumorphicTheme.currentTheme(context);

    return Neumorphic(
      style: NeumorphicStyle(
        depth: file.isSelected ? -2 : 2,
        intensity: 0.5,
        boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
        color: file.isSelected
            ? theme.colorScheme.primary.withOpacity(0.08)
            : neuTheme.baseColor,
      ),
      child: InkWell(
        onTap: selectable ? onSelect : onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              _buildThumbnail(theme),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          file.formattedSize,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '·',
                          style: TextStyle(color: theme.hintColor),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            timeago.format(file.modified),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.hintColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (file.formattedDuration != null)
                          Text(
                            file.formattedDuration!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (selectable)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    file.isSelected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: file.isSelected
                        ? theme.colorScheme.primary
                        : theme.hintColor,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(ThemeData theme) {
    final isImage = file.category == FileCategory.image;
    final isVideo = file.category == FileCategory.video;

    if ((isImage || isVideo) && file.thumbnailPath != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(file.thumbnailPath!),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildIconThumbnail(theme),
              ),
              if (isVideo)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow, color: Colors.white, size: 16),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (isImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Image.file(
            File(file.path),
            fit: BoxFit.cover,
            cacheWidth: 96,
            errorBuilder: (_, __, ___) => _buildIconThumbnail(theme),
          ),
        ),
      );
    }

    return _buildIconThumbnail(theme);
  }

  Widget _buildIconThumbnail(ThemeData theme) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: _getCategoryColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        _getCategoryIcon(),
        color: _getCategoryColor(),
        size: 24,
      ),
    );
  }

  IconData _getCategoryIcon() {
    switch (file.category) {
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

  Color _getCategoryColor() {
    switch (file.category) {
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

class FileGridTile extends StatelessWidget {
  final FileItem file;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selectable;
  final VoidCallback? onSelect;

  const FileGridTile({
    super.key,
    required this.file,
    this.onTap,
    this.onLongPress,
    this.selectable = false,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: selectable ? onSelect : onTap,
      onLongPress: onLongPress,
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: file.isSelected ? -2 : 2,
          intensity: 0.5,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(12)),
          color: file.isSelected
              ? theme.colorScheme.primary.withOpacity(0.08)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: _buildGridImage(theme),
                  ),
                  if (file.category == FileCategory.video && file.formattedDuration != null)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          file.formattedDuration!,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  if (selectable)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Icon(
                        file.isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: file.isSelected ? theme.colorScheme.primary : Colors.white,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                file.name,
                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridImage(ThemeData theme) {
    if (file.category == FileCategory.image) {
      return Image.file(
        File(file.path),
        fit: BoxFit.cover,
        cacheWidth: 200,
        errorBuilder: (_, __, ___) => _placeholder(theme),
      );
    }
    if (file.thumbnailPath != null) {
      return Image.file(
        File(file.thumbnailPath!),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(theme),
      );
    }
    return _placeholder(theme);
  }

  Widget _placeholder(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surfaceVariant,
      child: Icon(
        file.category == FileCategory.video
            ? Icons.videocam_rounded
            : Icons.image_rounded,
        size: 40,
        color: theme.hintColor,
      ),
    );
  }
}
