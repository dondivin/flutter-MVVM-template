import 'package:equatable/equatable.dart';

class AudioTrack extends Equatable {
  final int id;
  final String title;
  final String artist;
  final String album;
  final String genre;
  final int durationMs;
  final String filePath;
  final int sizeBytes;
  final String? albumArtPath;
  final DateTime? dateAdded;

  const AudioTrack({
    required this.id,
    required this.title,
    this.artist = 'Unknown Artist',
    this.album = 'Unknown Album',
    this.genre = '',
    required this.durationMs,
    required this.filePath,
    required this.sizeBytes,
    this.albumArtPath,
    this.dateAdded,
  });

  String get formattedDuration {
    final mins = (durationMs / 60000).floor();
    final secs = ((durationMs % 60000) / 1000).floor();
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }

  String get formattedSize {
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  List<Object?> get props => [id, filePath];
}
