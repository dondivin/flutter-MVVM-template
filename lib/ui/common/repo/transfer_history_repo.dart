import 'package:fileshare/app/app.locator.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/peer_device_model.dart';
import 'package:fileshare/ui/common/model/transfer_task_model.dart';
import 'package:fileshare/ui/services/local_db_service.dart';

class TransferHistoryRepo {
  final LocalDbService _db = locator<LocalDbService>();

  Future<void> save(TransferTask task) async {
    await _db.transferHistoryBox.put(task.id, _toMap(task));
  }

  List<TransferTask> getAll() {
    return _db.transferHistoryBox.values
        .map((e) => _fromMap(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  TransferTask? getById(String id) {
    final raw = _db.transferHistoryBox.get(id);
    if (raw == null) return null;
    return _fromMap(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> delete(String id) async {
    await _db.transferHistoryBox.delete(id);
  }

  Future<void> clearAll() async {
    await _db.transferHistoryBox.clear();
  }

  List<TransferTask> getSent() =>
      getAll().where((t) => t.direction == TransferDirection.send).toList();

  List<TransferTask> getReceived() =>
      getAll().where((t) => t.direction == TransferDirection.receive).toList();

  // ── Serialisation ──

  Map<String, dynamic> _toMap(TransferTask task) {
    return {
      'id': task.id,
      'direction': task.direction.index,
      'status': task.status.index,
      'bytesTransferred': task.bytesTransferred,
      'totalBytes': task.totalBytes,
      'speedBytesPerSec': task.speedBytesPerSec,
      'startedAt': task.startedAt.toIso8601String(),
      'completedAt': task.completedAt?.toIso8601String(),
      'errorMessage': task.errorMessage,
      'currentFileIndex': task.currentFileIndex,
      'peer': {
        'endpointId': task.peer.endpointId,
        'name': task.peer.name,
        'deviceModel': task.peer.deviceModel,
        'state': task.peer.state.index,
        'discoveredAt': task.peer.discoveredAt.toIso8601String(),
      },
      'files': task.files
          .map((f) => {
                'path': f.path,
                'name': f.name,
                'extension': f.extension,
                'sizeBytes': f.sizeBytes,
                'modified': f.modified.toIso8601String(),
                'category': f.category.index,
              })
          .toList(),
    };
  }

  TransferTask _fromMap(Map<String, dynamic> map) {
    final peerMap = Map<String, dynamic>.from(map['peer'] as Map);
    final filesList = (map['files'] as List)
        .map((e) {
          final m = Map<String, dynamic>.from(e as Map);
          return FileItem(
            path: m['path'] as String,
            name: m['name'] as String,
            extension: m['extension'] as String,
            sizeBytes: m['sizeBytes'] as int,
            modified: DateTime.parse(m['modified'] as String),
            category: FileCategory.values[m['category'] as int],
          );
        })
        .toList();

    return TransferTask(
      id: map['id'] as String,
      direction: TransferDirection.values[map['direction'] as int],
      status: TransferStatus.values[map['status'] as int],
      bytesTransferred: map['bytesTransferred'] as int,
      totalBytes: map['totalBytes'] as int,
      speedBytesPerSec: (map['speedBytesPerSec'] as num).toDouble(),
      startedAt: DateTime.parse(map['startedAt'] as String),
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      errorMessage: map['errorMessage'] as String?,
      currentFileIndex: map['currentFileIndex'] as int,
      peer: PeerDevice(
        endpointId: peerMap['endpointId'] as String,
        name: peerMap['name'] as String,
        deviceModel: peerMap['deviceModel'] as String?,
        state: PeerConnectionState.values[peerMap['state'] as int],
        discoveredAt: DateTime.parse(peerMap['discoveredAt'] as String),
      ),
      files: filesList,
    );
  }
}
