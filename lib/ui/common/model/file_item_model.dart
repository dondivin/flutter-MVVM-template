import 'package:equatable/equatable.dart';
import 'package:fileshare/ui/common/constants/blocked_file_types.dart';

enum FileCategory {
  image,
  video,
  audio,
  document,
  archive,
  other;

  String get label {
    switch (this) {
      case FileCategory.image:
        return 'Images';
      case FileCategory.video:
        return 'Videos';
      case FileCategory.audio:
        return 'Music';
      case FileCategory.document:
        return 'Documents';
      case FileCategory.archive:
        return 'Archives';
      case FileCategory.other:
        return 'Other';
    }
  }

  String get icon {
    switch (this) {
      case FileCategory.image:
        return '🖼️';
      case FileCategory.video:
        return '🎬';
      case FileCategory.audio:
        return '🎵';
      case FileCategory.document:
        return '📄';
      case FileCategory.archive:
        return '📦';
      case FileCategory.other:
        return '📎';
    }
  }

  static FileCategory fromExtension(String ext) {
    final lower = ext.toLowerCase();
    if (BlockedFileTypes.extensions.contains(lower)) return FileCategory.other;

    if (_imageExtensions.contains(lower)) return FileCategory.image;
    if (_videoExtensions.contains(lower)) return FileCategory.video;
    if (_audioExtensions.contains(lower)) return FileCategory.audio;
    if (_documentExtensions.contains(lower)) return FileCategory.document;
    if (_archiveExtensions.contains(lower)) return FileCategory.archive;
    return FileCategory.other;
  }

  static const _imageExtensions = {
    'jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp', 'svg', 'heic', 'heif', 'tiff', 'ico',
  };
  static const _videoExtensions = {
    'mp4', 'mkv', 'avi', 'mov', 'flv', 'webm', '3gp', 'wmv', 'm4v', 'ts', 'mpeg', 'mpg',
  };
  static const _audioExtensions = {
    'mp3', 'aac', 'flac', 'wav', 'ogg', 'wma', 'm4a', 'opus', 'aiff', 'ape', 'amr',
  };
  static const _documentExtensions = {
    'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'rtf', 'csv', 'json',
    'xml', 'html', 'htm', 'md', 'odt', 'ods', 'odp',
  };
  static const _archiveExtensions = {
    'zip', 'rar', '7z', 'tar', 'gz', 'bz2', 'xz', 'iso',
  };
}

class FileItem extends Equatable {
  final String path;
  final String name;
  final String extension;
  final int sizeBytes;
  final DateTime modified;
  final FileCategory category;
  final String? thumbnailPath;
  final int? durationMs;
  final bool isSelected;

  const FileItem({
    required this.path,
    required this.name,
    required this.extension,
    required this.sizeBytes,
    required this.modified,
    required this.category,
    this.thumbnailPath,
    this.durationMs,
    this.isSelected = false,
  });

  FileItem copyWith({
    String? path,
    String? name,
    String? extension,
    int? sizeBytes,
    DateTime? modified,
    FileCategory? category,
    String? thumbnailPath,
    int? durationMs,
    bool? isSelected,
  }) {
    return FileItem(
      path: path ?? this.path,
      name: name ?? this.name,
      extension: extension ?? this.extension,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      modified: modified ?? this.modified,
      category: category ?? this.category,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      durationMs: durationMs ?? this.durationMs,
      isSelected: isSelected ?? this.isSelected,
    );
  }

  bool get isBlocked => BlockedFileTypes.isBlocked(path);

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    if (sizeBytes < 1024 * 1024 * 1024) {
      return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(sizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String? get formattedDuration {
    if (durationMs == null) return null;
    final total = Duration(milliseconds: durationMs!);
    final h = total.inHours;
    final m = total.inMinutes.remainder(60);
    final s = total.inSeconds.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}:${s.toString().padLeft(2, '0')}';
    return '0:${s.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [path, name, sizeBytes, modified, category, isSelected];
}

class FileGroup extends Equatable {
  final FileCategory category;
  final int fileCount;
  final int totalSizeBytes;
  final List<FileItem> files;

  const FileGroup({
    required this.category,
    required this.fileCount,
    required this.totalSizeBytes,
    required this.files,
  });

  String get formattedSize {
    if (totalSizeBytes < 1024) return '$totalSizeBytes B';
    if (totalSizeBytes < 1024 * 1024) {
      return '${(totalSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    if (totalSizeBytes < 1024 * 1024 * 1024) {
      return '${(totalSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(totalSizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  List<Object?> get props => [category, fileCount, totalSizeBytes];
}

class StorageInfo extends Equatable {
  final int totalBytes;
  final int usedBytes;
  final int freeBytes;

  const StorageInfo({
    required this.totalBytes,
    required this.usedBytes,
    required this.freeBytes,
  });

  double get usedPercentage => totalBytes > 0 ? usedBytes / totalBytes : 0;

  String get formattedTotal => _format(totalBytes);
  String get formattedUsed => _format(usedBytes);
  String get formattedFree => _format(freeBytes);

  static String _format(int bytes) {
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  @override
  List<Object?> get props => [totalBytes, usedBytes, freeBytes];
}
