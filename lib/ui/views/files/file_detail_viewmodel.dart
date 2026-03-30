import 'dart:io';

import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:fileshare/app/app.router.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/views/transfer/device_discovery_viewmodel.dart';

class FileDetailViewModel extends AppBaseViewModel {
  final FileItem file;

  FileDetailViewModel({required this.file});

  bool get fileExists => File(file.path).existsSync();

  String get formattedSize => file.formattedSize;

  String get formattedDate =>
      DateFormat('MMM d, yyyy  h:mm a').format(file.modified);

  String get filePermissions {
    try {
      final stat = FileStat.statSync(file.path);
      final mode = stat.modeString();
      return mode;
    } catch (_) {
      return 'Unknown';
    }
  }

  Future<void> openFile() async {
    await runSafe(() async {
      final result = await OpenFile.open(file.path);
      if (result.type != ResultType.done) {
        throw Exception(result.message);
      }
    }, errorMessage: 'Could not open file');
  }

  Future<void> shareFile() async {
    navigationService.navigateToDeviceDiscoveryView(
      mode: DiscoveryMode.send,
    );
  }

  Future<void> deleteFile() async {
    final response = await dialogService.showConfirmationDialog(
      title: 'Delete File',
      description:
          'Are you sure you want to delete "${file.name}"? This cannot be undone.',
      confirmationTitle: 'Delete',
      cancelTitle: 'Cancel',
    );

    if (response?.confirmed != true) return;

    await runSafe(() async {
      final f = File(file.path);
      if (await f.exists()) {
        await f.delete();
      }
      navigationService.back();
    }, errorMessage: 'Could not delete file');
  }
}
