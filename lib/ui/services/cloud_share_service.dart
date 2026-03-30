import 'dart:io';

import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/constants/blocked_file_types.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/share_link_model.dart';
import 'package:fileshare/ui/services/authentication_service.dart';
import 'package:fileshare/ui/services/firestore_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';
import 'package:fileshare/ui/services/media_upload_service.dart';

const _collection = 'share_links';

class CloudShareService with ListenableServiceMixin {
  final _auth = locator<AuthenticationService>();
  final _firestore = locator<FirestoreService>();
  final _mediaUpload = locator<MediaUploadService>();

  final ReactiveValue<bool> _isUploading = ReactiveValue<bool>(false);
  final ReactiveValue<double> _uploadProgress = ReactiveValue<double>(0);
  final ReactiveValue<List<ShareLink>> _shareLinks =
      ReactiveValue<List<ShareLink>>([]);

  bool get isUploading => _isUploading.value;
  double get uploadProgress => _uploadProgress.value;
  List<ShareLink> get shareLinks => _shareLinks.value;

  CloudShareService() {
    listenToReactiveValues([_isUploading, _uploadProgress, _shareLinks]);
  }

  String? get _currentUserId => _auth.firebaseUser?.uid;

  Future<ShareLink> uploadAndShare(
    FileItem fileItem, {
    Duration expiry = const Duration(hours: 24),
  }) async {
    if (BlockedFileTypes.isBlocked(fileItem.path)) {
      throw Exception(BlockedFileTypes.userMessage);
    }

    final userId = _currentUserId;
    if (userId == null) throw Exception('You must be signed in to share files');

    final file = File(fileItem.path);
    if (!file.existsSync()) throw Exception('File not found');

    try {
      _isUploading.value = true;
      _uploadProgress.value = 0;
      notifyListeners();

      final downloadUrl = await _mediaUpload.uploadMedia(
        file: file,
        folder: 'cloud_share/$userId',
        onProgress: (progress) {
          _uploadProgress.value = progress;
          notifyListeners();
        },
      );

      final now = DateTime.now();
      final link = ShareLink(
        id: '',
        fileName: fileItem.name,
        downloadUrl: downloadUrl,
        fileSizeBytes: fileItem.sizeBytes,
        fileType: fileItem.extension,
        createdAt: now,
        expiresAt: now.add(expiry),
        ownerId: userId,
      );

      final docId = await _firestore.add(_collection, link.toFirestore());
      if (docId == null) throw Exception('Failed to save share link');

      final saved = link.copyWith(id: docId);
      _shareLinks.value = [saved, ..._shareLinks.value];
      notifyListeners();

      LoggerService.info('File shared: ${fileItem.name}', tag: 'CloudShare');
      return saved;
    } finally {
      _isUploading.value = false;
      _uploadProgress.value = 0;
      notifyListeners();
    }
  }

  Future<void> getMyShareLinks() async {
    final userId = _currentUserId;
    if (userId == null) return;

    try {
      final docs = await _firestore.getAll(
        _collection,
        whereField: 'ownerId',
        whereValue: userId,
        orderByField: 'createdAt',
        descending: true,
      );

      _shareLinks.value = docs.map(ShareLink.fromFirestore).toList();
      notifyListeners();
    } catch (e) {
      LoggerService.error('Failed to fetch share links', tag: 'CloudShare', error: e);
    }
  }

  Future<ShareLink?> getShareLink(String linkId) async {
    final doc = await _firestore.getById(_collection, linkId);
    if (doc == null) return null;
    return ShareLink.fromFirestore(doc);
  }

  Future<bool> deleteShareLink(String linkId) async {
    try {
      final deleted = await _firestore.delete(_collection, linkId);
      if (deleted) {
        _shareLinks.value =
            _shareLinks.value.where((l) => l.id != linkId).toList();
        notifyListeners();
        LoggerService.info('Share link deleted: $linkId', tag: 'CloudShare');
      }
      return deleted;
    } catch (e) {
      LoggerService.error('Failed to delete share link', tag: 'CloudShare', error: e);
      return false;
    }
  }
}
