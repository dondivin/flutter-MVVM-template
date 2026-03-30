import 'dart:io';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/common/repo/transfer_history_repo.dart';
import 'package:fileshare/ui/common/utils/snackbar_helper.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/p2p_connection_service.dart';
import 'package:fileshare/ui/services/theme_service.dart';

class ProfileViewModel extends AppBaseViewModel {
  final _p2p = locator<P2PConnectionService>();
  final _themeService = locator<ThemeService>();
  final _localDb = locator<LocalDbService>();
  final _historyRepo = TransferHistoryRepo();

  String get deviceName => _p2p.userName;
  String get devicePlatform => Platform.operatingSystem;
  String get deviceVersion => Platform.operatingSystemVersion;

  bool get isDarkMode => _themeService.isDarkMode;

  // Transfer stats
  List<TransferTask> get allTransfers => _historyRepo.getAll();
  int get totalTransfers => allTransfers.length;
  int get totalSent =>
      allTransfers.where((t) => t.direction == TransferDirection.send).length;
  int get totalReceived =>
      allTransfers.where((t) => t.direction == TransferDirection.receive).length;
  int get successfulTransfers =>
      allTransfers.where((t) => t.status == TransferStatus.completed).length;
  String get totalDataTransferred {
    final bytes = allTransfers.fold<int>(0, (sum, t) => sum + t.bytesTransferred);
    return _formatBytes(bytes);
  }

  String get deviceInitial => deviceName.isNotEmpty ? deviceName[0].toUpperCase() : '?';

  Future<void> init() async {
    rebuildUi();
  }

  Future<void> editDeviceName(String newName) async {
    if (newName.trim().isEmpty) return;
    await _localDb.setPreference('device_name', newName.trim());
    rebuildUi();
    SnackbarHelper.info('Device name updated');
  }

  Future<void> toggleTheme() async {
    await _themeService.toggleTheme();
    SnackbarHelper.info(isDarkMode ? 'Dark mode enabled' : 'Light mode enabled');
    rebuildUi();
  }

  Future<void> clearTransferHistory() async {
    await _historyRepo.clearAll();
    rebuildUi();
    SnackbarHelper.info('Transfer history cleared');
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}
