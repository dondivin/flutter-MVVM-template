import 'dart:async';

import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/ui/services/logger_service.dart';

class ShareIntentService with ListenableServiceMixin {
  final ReactiveValue<List<SharedMediaFile>> _pendingFiles =
      ReactiveValue<List<SharedMediaFile>>([]);

  List<SharedMediaFile> get pendingFiles => _pendingFiles.value;
  bool get hasPendingFiles => _pendingFiles.value.isNotEmpty;

  StreamSubscription<List<SharedMediaFile>>? _intentSub;

  ShareIntentService() {
    listenToReactiveValues([_pendingFiles]);
  }

  Future<void> init() async {
    try {
      final initial = await ReceiveSharingIntent.instance.getInitialMedia();
      if (initial.isNotEmpty) {
        _pendingFiles.value = initial;
        notifyListeners();
        LoggerService.info(
          'Received ${initial.length} file(s) from initial intent',
          tag: 'ShareIntent',
        );
        ReceiveSharingIntent.instance.reset();
      }
    } catch (e) {
      LoggerService.error('Failed to get initial media', tag: 'ShareIntent', error: e);
    }

    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen(
      (files) {
        if (files.isNotEmpty) {
          _pendingFiles.value = [..._pendingFiles.value, ...files];
          notifyListeners();
          LoggerService.info(
            'Received ${files.length} shared file(s)',
            tag: 'ShareIntent',
          );
        }
      },
      onError: (error) {
        LoggerService.error('Share intent stream error', tag: 'ShareIntent', error: error);
      },
    );
  }

  List<SharedMediaFile> getSharedFiles() => List.unmodifiable(_pendingFiles.value);

  void clearSharedFiles() {
    _pendingFiles.value = [];
    notifyListeners();
  }

  void dispose() {
    _intentSub?.cancel();
  }
}
