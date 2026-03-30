import 'package:equatable/equatable.dart';
import 'package:fileshare/ui/common/model/file_item_model.dart';
import 'package:fileshare/ui/common/model/peer_device_model.dart';

enum TransferDirection { send, receive }
enum TransferStatus { queued, inProgress, completed, failed, cancelled }

class TransferTask extends Equatable {
  final String id;
  final List<FileItem> files;
  final PeerDevice peer;
  final TransferDirection direction;
  final TransferStatus status;
  final int bytesTransferred;
  final int totalBytes;
  final double speedBytesPerSec;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? errorMessage;
  final int currentFileIndex;

  const TransferTask({
    required this.id,
    required this.files,
    required this.peer,
    required this.direction,
    this.status = TransferStatus.queued,
    this.bytesTransferred = 0,
    this.totalBytes = 0,
    this.speedBytesPerSec = 0,
    required this.startedAt,
    this.completedAt,
    this.errorMessage,
    this.currentFileIndex = 0,
  });

  double get progress => totalBytes > 0 ? bytesTransferred / totalBytes : 0;

  String get formattedProgress {
    return '${(progress * 100).toStringAsFixed(1)}%';
  }

  String get formattedSpeed {
    if (speedBytesPerSec < 1024 * 1024) {
      return '${(speedBytesPerSec / 1024).toStringAsFixed(1)} KB/s';
    }
    return '${(speedBytesPerSec / (1024 * 1024)).toStringAsFixed(1)} MB/s';
  }

  String get formattedEta {
    if (speedBytesPerSec <= 0) return '--';
    final remaining = totalBytes - bytesTransferred;
    final seconds = remaining / speedBytesPerSec;
    if (seconds < 60) return '${seconds.toInt()}s';
    if (seconds < 3600) return '${(seconds / 60).toInt()}m ${(seconds % 60).toInt()}s';
    return '${(seconds / 3600).toInt()}h ${((seconds % 3600) / 60).toInt()}m';
  }

  String get formattedBytesTransferred {
    return _formatBytes(bytesTransferred);
  }

  String get formattedTotalBytes {
    return _formatBytes(totalBytes);
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  TransferTask copyWith({
    TransferStatus? status,
    int? bytesTransferred,
    int? totalBytes,
    double? speedBytesPerSec,
    DateTime? completedAt,
    String? errorMessage,
    int? currentFileIndex,
  }) {
    return TransferTask(
      id: id,
      files: files,
      peer: peer,
      direction: direction,
      status: status ?? this.status,
      bytesTransferred: bytesTransferred ?? this.bytesTransferred,
      totalBytes: totalBytes ?? this.totalBytes,
      speedBytesPerSec: speedBytesPerSec ?? this.speedBytesPerSec,
      startedAt: startedAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      currentFileIndex: currentFileIndex ?? this.currentFileIndex,
    );
  }

  @override
  List<Object?> get props => [id, status, bytesTransferred, totalBytes, currentFileIndex];
}
