import 'package:file_picker/file_picker.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/share_link_model.dart';
import 'package:fileshare/ui/common/base_viewmodel.dart';
import 'package:fileshare/ui/common/utils/snackbar_helper.dart';
import 'package:fileshare/ui/services/cloud_share_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

class CloudShareViewModel extends AppBaseViewModel {
  final _cloudShare = locator<CloudShareService>();

  bool get isUploading => _cloudShare.isUploading;
  double get uploadProgress => _cloudShare.uploadProgress;
  List<ShareLink> get shareLinks => _cloudShare.shareLinks;
  bool get hasLinks => shareLinks.isNotEmpty;

  @override
  List<ListenableServiceMixin> get listenableServices =>
      [...super.listenableServices, _cloudShare];

  Future<void> initialise() async {
    await runOnline(() => _cloudShare.getMyShareLinks());
  }

  Future<void> pickAndUpload() async {
    try {
      final result = await FilePicker.platform.pickFiles();
      if (result == null || result.files.isEmpty) return;

      final picked = result.files.first;
      if (picked.path == null) return;

      final file = File(picked.path!);
      final stat = file.statSync();
      final ext = p.extension(picked.path!).replaceFirst('.', '').toLowerCase();

      final fileItem = FileItem(
        path: picked.path!,
        name: picked.name,
        extension: ext,
        sizeBytes: stat.size,
        modified: stat.modified,
        category: FileCategory.fromExtension(ext),
      );

      await runOnline(() => _cloudShare.uploadAndShare(fileItem));
      SnackbarHelper.success('Link created! Tap to copy.');
    } catch (e) {
      LoggerService.error('Upload failed', tag: 'CloudShare', error: e);
      SnackbarHelper.error(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> deleteLink(ShareLink link) async {
    final confirmed = await dialogService.showConfirmationDialog(
      title: 'Delete Share Link',
      description:
          'Delete the share link for "${link.fileName}"? The file will no longer be accessible.',
      confirmationTitle: 'Delete',
      cancelTitle: 'Cancel',
    );
    if (confirmed?.confirmed != true) return;

    await runOnline(() => _cloudShare.deleteShareLink(link.id));
  }

  Future<void> refresh() async {
    await runOnline(() => _cloudShare.getMyShareLinks());
  }
}
