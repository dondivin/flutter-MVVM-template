import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/common/constants/blocked_file_types.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/services/logger_service.dart';
import 'package:fileshare/ui/services/permission_service.dart';

class FileScannerService with ListenableServiceMixin {
  final PermissionService _permissionService;

  final ReactiveValue<bool> _isScanning = ReactiveValue<bool>(false);
  bool get isScanning => _isScanning.value;

  final ReactiveValue<StorageInfo?> _storageInfo = ReactiveValue<StorageInfo?>(null);
  StorageInfo? get storageInfo => _storageInfo.value;

  final Map<FileCategory, FileGroup> _fileGroups = {};
  Map<FileCategory, FileGroup> get fileGroups => Map.unmodifiable(_fileGroups);

  List<FileItem> _recentFiles = [];
  List<FileItem> get recentFiles => List.unmodifiable(_recentFiles);

  List<FileItem> _allFiles = [];
  List<FileItem> get allFiles => List.unmodifiable(_allFiles);

  FileScannerService(this._permissionService) {
    listenToReactiveValues([_isScanning, _storageInfo]);
  }

  Future<bool> requestPermissions() async {
    return await _permissionService.requestAllMedia();
  }

  Future<void> scanFiles() async {
    if (_isScanning.value) return;

    _isScanning.value = true;
    notifyListeners();

    try {
      await _loadStorageInfo();

      final scanPaths = await _getScanPaths();
      final files = await compute(_scanFilesInIsolate, scanPaths);

      _allFiles = files;
      _groupFiles(files);
      _recentFiles = List.from(files)
        ..sort((a, b) => b.modified.compareTo(a.modified));
      if (_recentFiles.length > 50) {
        _recentFiles = _recentFiles.sublist(0, 50);
      }

      LoggerService.info(
        'Scan complete: ${files.length} files found',
        tag: 'FileScanner',
      );
    } catch (e) {
      LoggerService.error('File scan failed: $e', tag: 'FileScanner');
    } finally {
      _isScanning.value = false;
      notifyListeners();
    }
  }

  List<FileItem> getFilesByCategory(FileCategory category) {
    return _fileGroups[category]?.files ?? [];
  }

  List<FileItem> searchFiles(String query) {
    if (query.isEmpty) return [];
    final lower = query.toLowerCase();
    return _allFiles.where((f) => f.name.toLowerCase().contains(lower)).toList();
  }

  void _groupFiles(List<FileItem> files) {
    _fileGroups.clear();

    final grouped = <FileCategory, List<FileItem>>{};
    for (final file in files) {
      grouped.putIfAbsent(file.category, () => []).add(file);
    }

    for (final entry in grouped.entries) {
      final totalSize = entry.value.fold<int>(0, (sum, f) => sum + f.sizeBytes);
      _fileGroups[entry.key] = FileGroup(
        category: entry.key,
        fileCount: entry.value.length,
        totalSizeBytes: totalSize,
        files: entry.value,
      );
    }
  }

  Future<void> _loadStorageInfo() async {
    try {
      if (Platform.isAndroid) {
        final stat = await FileStat.stat('/storage/emulated/0');
        // On Android, we use statfs-like approach via directory
        final dir = Directory('/storage/emulated/0');
        if (await dir.exists()) {
          // Approximate: use ProcessResult from df command
          final result = await Process.run('df', ['/storage/emulated/0']);
          if (result.exitCode == 0) {
            final lines = (result.stdout as String).split('\n');
            if (lines.length > 1) {
              final parts = lines[1].split(RegExp(r'\s+'));
              if (parts.length >= 4) {
                final totalKb = int.tryParse(parts[1]) ?? 0;
                final usedKb = int.tryParse(parts[2]) ?? 0;
                final freeKb = int.tryParse(parts[3]) ?? 0;
                _storageInfo.value = StorageInfo(
                  totalBytes: totalKb * 1024,
                  usedBytes: usedKb * 1024,
                  freeBytes: freeKb * 1024,
                );
              }
            }
          }
        }
      } else if (Platform.isIOS) {
        // iOS doesn't expose total device storage easily via dart:io
        // Will be populated by platform channel if needed
        _storageInfo.value = null;
      }
    } catch (e) {
      LoggerService.warning('Could not load storage info: $e', tag: 'FileScanner');
    }
  }

  Future<List<String>> _getScanPaths() async {
    final paths = <String>[];

    if (Platform.isAndroid) {
      const basePaths = [
        '/storage/emulated/0/DCIM',
        '/storage/emulated/0/Pictures',
        '/storage/emulated/0/Movies',
        '/storage/emulated/0/Music',
        '/storage/emulated/0/Download',
        '/storage/emulated/0/Documents',
        '/storage/emulated/0/Video',
        '/storage/emulated/0/Audio',
      ];
      for (final p in basePaths) {
        if (await Directory(p).exists()) paths.add(p);
      }
      // Also scan root if no specific folders found
      if (paths.isEmpty) paths.add('/storage/emulated/0');
    } else if (Platform.isIOS) {
      // iOS: scan app's document directory (limited by sandbox)
      // Real file access will use photo picker / media library
      paths.add('/var/mobile/Media');
    }

    return paths;
  }
}

/// Runs in a separate isolate for performance.
List<FileItem> _scanFilesInIsolate(List<String> scanPaths) {
  final files = <FileItem>[];

  for (final scanPath in scanPaths) {
    try {
      final dir = Directory(scanPath);
      if (!dir.existsSync()) continue;

      final entities = dir.listSync(recursive: true, followLinks: false);
      for (final entity in entities) {
        if (entity is! File) continue;

        try {
          final stat = entity.statSync();
          if (stat.size == 0) continue;

          final name = entity.path.split('/').last;
          if (name.startsWith('.')) continue; // Skip hidden files

          final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
          if (ext.isEmpty) continue;

          // Policy: skip blocked file types (APKs etc.)
          if (BlockedFileTypes.extensions.contains(ext)) continue;

          final category = FileCategory.fromExtension(ext);
          // Skip 'other' category during initial scan to reduce noise
          if (category == FileCategory.other) continue;

          files.add(FileItem(
            path: entity.path,
            name: name,
            extension: ext,
            sizeBytes: stat.size,
            modified: stat.modified,
            category: category,
          ));
        } catch (_) {
          // Skip files we can't stat (permission issues)
        }
      }
    } catch (_) {
      // Skip directories we can't list
    }
  }

  return files;
}
