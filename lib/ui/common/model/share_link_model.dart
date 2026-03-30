import 'package:equatable/equatable.dart';

class ShareLink extends Equatable {
  final String id;
  final String fileName;
  final String downloadUrl;
  final int fileSizeBytes;
  final String fileType;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String ownerId;
  final int downloadCount;

  const ShareLink({
    required this.id,
    required this.fileName,
    required this.downloadUrl,
    required this.fileSizeBytes,
    required this.fileType,
    required this.createdAt,
    required this.expiresAt,
    required this.ownerId,
    this.downloadCount = 0,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Duration get timeRemaining {
    final remaining = expiresAt.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  String get formattedExpiry {
    if (isExpired) return 'Expired';
    final r = timeRemaining;
    if (r.inDays > 0) return '${r.inDays}d ${r.inHours.remainder(24)}h left';
    if (r.inHours > 0) return '${r.inHours}h ${r.inMinutes.remainder(60)}m left';
    return '${r.inMinutes}m left';
  }

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    if (fileSizeBytes < 1024 * 1024 * 1024) {
      return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(fileSizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fileName': fileName,
      'downloadUrl': downloadUrl,
      'fileSizeBytes': fileSizeBytes,
      'fileType': fileType,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'ownerId': ownerId,
      'downloadCount': downloadCount,
    };
  }

  factory ShareLink.fromFirestore(Map<String, dynamic> data) {
    return ShareLink(
      id: data['id'] as String? ?? data['uid'] as String? ?? '',
      fileName: data['fileName'] as String? ?? '',
      downloadUrl: data['downloadUrl'] as String? ?? '',
      fileSizeBytes: data['fileSizeBytes'] as int? ?? 0,
      fileType: data['fileType'] as String? ?? '',
      createdAt: _parseDate(data['createdAt']),
      expiresAt: _parseDate(data['expiresAt']),
      ownerId: data['ownerId'] as String? ?? '',
      downloadCount: data['downloadCount'] as int? ?? 0,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  ShareLink copyWith({
    String? id,
    String? fileName,
    String? downloadUrl,
    int? fileSizeBytes,
    String? fileType,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? ownerId,
    int? downloadCount,
  }) {
    return ShareLink(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      downloadUrl: downloadUrl ?? this.downloadUrl,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      fileType: fileType ?? this.fileType,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      ownerId: ownerId ?? this.ownerId,
      downloadCount: downloadCount ?? this.downloadCount,
    );
  }

  @override
  List<Object?> get props => [id, fileName, downloadUrl, ownerId, expiresAt];
}
