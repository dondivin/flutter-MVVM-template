import 'dart:io';
import 'dart:typed_data';

import 'package:nearby_connections/nearby_connections.dart';
import 'package:path_provider/path_provider.dart';
import 'package:stacked/stacked.dart';
import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/constants/blocked_file_types.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/peer_device_model.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/services/local_db_service.dart';
import 'package:fileshare/ui/services/logger_service.dart';
import 'package:fileshare/ui/services/p2p_connection_service.dart';

class TransferService with ListenableServiceMixin {
  static const _tag = 'Transfer';

  final _p2p = locator<P2PConnectionService>();
  final _localDb = locator<LocalDbService>();

  final ReactiveValue<TransferTask?> _activeTransfer =
      ReactiveValue<TransferTask?>(null);
  TransferTask? get activeTransfer => _activeTransfer.value;

  List<TransferTask> _transferHistory = [];
  List<TransferTask> get transferHistory => List.unmodifiable(_transferHistory);

  /// Maps payload IDs to their originating file paths (for sends)
  /// or destination names (for receives).
  final Map<int, String> _payloadFileMap = {};

  /// Tracks per-payload bytes for speed calculation.
  int _lastBytesTransferred = 0;
  DateTime _lastSpeedSample = DateTime.now();

  TransferService() {
    listenToReactiveValues([_activeTransfer]);
    _loadHistory();
    _bindCallbacks();
  }

  void _bindCallbacks() {
    _p2p.onPayloadReceived = _onPayloadReceived;
    _p2p.onPayloadTransferUpdate = _onPayloadTransferUpdate;
  }

  // ── Send Files ──

  Future<void> sendFiles(List<FileItem> files, String endpointId) async {
    final filtered = files.where((f) => !BlockedFileTypes.isBlocked(f.path)).toList();
    if (filtered.isEmpty) {
      LoggerService.warning(
        'All files blocked by policy, nothing to send',
        tag: _tag,
      );
      return;
    }

    if (filtered.length < files.length) {
      LoggerService.info(
        '${files.length - filtered.length} blocked files excluded',
        tag: _tag,
      );
    }

    final peer = _p2p.connectedPeers
        .where((p) => p.endpointId == endpointId)
        .firstOrNull;
    if (peer == null) {
      LoggerService.error('Peer $endpointId not connected', tag: _tag);
      return;
    }

    final totalBytes = filtered.fold<int>(0, (sum, f) => sum + f.sizeBytes);
    final task = TransferTask(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      files: filtered,
      peer: peer,
      direction: TransferDirection.send,
      status: TransferStatus.inProgress,
      totalBytes: totalBytes,
      startedAt: DateTime.now(),
    );

    _activeTransfer.value = task;
    _lastBytesTransferred = 0;
    _lastSpeedSample = DateTime.now();
    notifyListeners();

    LoggerService.info(
      'Sending ${filtered.length} files (${task.formattedTotalBytes}) to ${peer.name}',
      tag: _tag,
    );

    try {
      // Send metadata header so the receiver knows file names/count
      final metadata = filtered.map((f) => '${f.name}|${f.sizeBytes}').join('\n');
      await _p2p.sendBytesPayload(
        endpointId,
        Uint8List.fromList(metadata.codeUnits),
      );

      for (var i = 0; i < filtered.length; i++) {
        if (_activeTransfer.value?.status == TransferStatus.cancelled) break;

        _activeTransfer.value = _activeTransfer.value?.copyWith(
          currentFileIndex: i,
        );
        notifyListeners();

        final payloadId = await _p2p.sendFilePayload(
          endpointId,
          filtered[i].path,
        );
        _payloadFileMap[payloadId] = filtered[i].name;
      }
    } catch (e) {
      LoggerService.error('Send failed: $e', tag: _tag);
      _failTransfer(e.toString());
    }
  }

  // ── Cancel ──

  Future<void> cancelTransfer() async {
    final task = _activeTransfer.value;
    if (task == null) return;

    for (final payloadId in _payloadFileMap.keys) {
      try {
        await _p2p.cancelPayload(payloadId);
      } catch (_) {}
    }

    _activeTransfer.value = task.copyWith(
      status: TransferStatus.cancelled,
      completedAt: DateTime.now(),
    );
    _finalizeTransfer();
    LoggerService.info('Transfer cancelled', tag: _tag);
  }

  // ── History ──

  void clearHistory() {
    _transferHistory = [];
    _localDb.clearTransferHistory();
    notifyListeners();
  }

  // ── Payload Callbacks ──

  void _onPayloadReceived(String endpointId, Payload payload) {
    if (payload.type == PayloadType.BYTES && payload.bytes != null) {
      _handleMetadataPayload(endpointId, payload.bytes!);
      return;
    }

    if (payload.type == PayloadType.FILE) {
      final uri = payload.uri;
      // ignore: deprecated_member_use
      final legacyPath = payload.filePath;
      _payloadFileMap[payload.id] = (uri != null && uri.isNotEmpty)
          ? uri
          : (legacyPath ?? 'unknown_${payload.id}');
      LoggerService.debug(
        'Receiving file payload ${payload.id}',
        tag: _tag,
      );
    }
  }

  void _onPayloadTransferUpdate(
      String endpointId, PayloadTransferUpdate update) {
    final task = _activeTransfer.value;
    if (task == null) return;

    if (update.status == PayloadStatus.IN_PROGRESS) {
      final now = DateTime.now();
      final elapsed = now.difference(_lastSpeedSample).inMilliseconds;
      double speed = task.speedBytesPerSec;
      if (elapsed > 500) {
        final delta = update.bytesTransferred - _lastBytesTransferred;
        speed = (delta / elapsed) * 1000;
        _lastBytesTransferred = update.bytesTransferred;
        _lastSpeedSample = now;
      }

      _activeTransfer.value = task.copyWith(
        bytesTransferred: update.bytesTransferred,
        totalBytes: update.totalBytes > 0 ? update.totalBytes : task.totalBytes,
        speedBytesPerSec: speed,
      );
      notifyListeners();
    } else if (update.status == PayloadStatus.SUCCESS) {
      _handlePayloadSuccess(endpointId, update.id);
    } else if (update.status == PayloadStatus.FAILURE) {
      _failTransfer('Payload ${update.id} failed');
    }
  }

  // ── Internal ──

  /// Parses the bytes-payload metadata header sent before file payloads.
  void _handleMetadataPayload(String endpointId, Uint8List bytes) {
    try {
      final metadata = String.fromCharCodes(bytes);
      final lines = metadata.split('\n').where((l) => l.contains('|')).toList();

      LoggerService.info(
        'Received metadata for ${lines.length} incoming files',
        tag: _tag,
      );

      if (_activeTransfer.value != null) return;

      final peer = _p2p.connectedPeers
          .where((p) => p.endpointId == endpointId)
          .firstOrNull;
      if (peer == null) return;

      int totalBytes = 0;
      final incomingFiles = <FileItem>[];
      for (final line in lines) {
        final parts = line.split('|');
        final name = parts[0];
        final size = int.tryParse(parts[1]) ?? 0;
        totalBytes += size;
        final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
        incomingFiles.add(FileItem(
          path: '',
          name: name,
          extension: ext,
          sizeBytes: size,
          modified: DateTime.now(),
          category: FileCategory.fromExtension(ext),
        ));
      }

      _activeTransfer.value = TransferTask(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        files: incomingFiles,
        peer: peer,
        direction: TransferDirection.receive,
        status: TransferStatus.inProgress,
        totalBytes: totalBytes,
        startedAt: DateTime.now(),
      );
      _lastBytesTransferred = 0;
      _lastSpeedSample = DateTime.now();
      notifyListeners();
    } catch (e) {
      LoggerService.error('Failed to parse metadata: $e', tag: _tag);
    }
  }

  Future<void> _handlePayloadSuccess(String endpointId, int payloadId) async {
    final task = _activeTransfer.value;
    if (task == null) return;

    if (task.direction == TransferDirection.receive) {
      await _moveReceivedFile(payloadId);
    }

    final nextIndex = task.currentFileIndex + 1;
    if (nextIndex >= task.files.length) {
      _activeTransfer.value = task.copyWith(
        status: TransferStatus.completed,
        bytesTransferred: task.totalBytes,
        completedAt: DateTime.now(),
        currentFileIndex: nextIndex,
      );
      _finalizeTransfer();
      LoggerService.info('Transfer completed', tag: _tag);
    } else {
      _activeTransfer.value = task.copyWith(currentFileIndex: nextIndex);
      notifyListeners();
    }
  }

  Future<void> _moveReceivedFile(int payloadId) async {
    try {
      final tempPath = _payloadFileMap[payloadId];
      if (tempPath == null || !await File(tempPath).exists()) return;

      final downloadsDir = Platform.isAndroid
          ? Directory('/storage/emulated/0/Download/FileShare')
          : await getApplicationDocumentsDirectory();

      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      final task = _activeTransfer.value;
      final currentIndex = task?.currentFileIndex ?? 0;
      final fileName = (task != null && currentIndex < task.files.length)
          ? task.files[currentIndex].name
          : 'received_$payloadId';

      final destPath = '${downloadsDir.path}/$fileName';
      await File(tempPath).rename(destPath);

      LoggerService.info('Saved received file: $destPath', tag: _tag);
    } catch (e) {
      LoggerService.error('Failed to move received file: $e', tag: _tag);
    }
  }

  void _failTransfer(String message) {
    final task = _activeTransfer.value;
    if (task == null) return;

    _activeTransfer.value = task.copyWith(
      status: TransferStatus.failed,
      errorMessage: message,
      completedAt: DateTime.now(),
    );
    _finalizeTransfer();
    LoggerService.error('Transfer failed: $message', tag: _tag);
  }

  void _finalizeTransfer() {
    final task = _activeTransfer.value;
    if (task != null) {
      _transferHistory = [task, ..._transferHistory];
      _persistTransfer(task);
    }
    _payloadFileMap.clear();
    _activeTransfer.value = null;
    notifyListeners();
  }

  Future<void> _persistTransfer(TransferTask task) async {
    try {
      await _localDb.addTransferRecord({
        'id': task.id,
        'direction': task.direction.name,
        'status': task.status.name,
        'peerName': task.peer.name,
        'peerEndpointId': task.peer.endpointId,
        'fileCount': task.files.length,
        'fileNames': task.files.map((f) => f.name).toList(),
        'totalBytes': task.totalBytes,
        'bytesTransferred': task.bytesTransferred,
        'startedAt': task.startedAt.toIso8601String(),
        'completedAt': task.completedAt?.toIso8601String(),
        'errorMessage': task.errorMessage,
      });
    } catch (e) {
      LoggerService.warning('Failed to persist transfer: $e', tag: _tag);
    }
  }

  void _loadHistory() {
    try {
      final records = _localDb.getTransferHistory();
      _transferHistory = records.map((r) {
        return TransferTask(
          id: r['id'] as String? ?? '',
          files: const [],
          peer: PeerDevice(
            endpointId: r['peerEndpointId'] as String? ?? '',
            name: r['peerName'] as String? ?? 'Unknown',
            discoveredAt: DateTime.now(),
          ),
          direction: r['direction'] == 'send'
              ? TransferDirection.send
              : TransferDirection.receive,
          status: TransferStatus.values.firstWhere(
            (s) => s.name == r['status'],
            orElse: () => TransferStatus.completed,
          ),
          totalBytes: r['totalBytes'] as int? ?? 0,
          bytesTransferred: r['bytesTransferred'] as int? ?? 0,
          startedAt: DateTime.tryParse(r['startedAt'] as String? ?? '') ??
              DateTime.now(),
          completedAt:
              DateTime.tryParse(r['completedAt'] as String? ?? ''),
          errorMessage: r['errorMessage'] as String?,
        );
      }).toList();
    } catch (e) {
      LoggerService.warning('Failed to load transfer history: $e', tag: _tag);
    }
  }
}
