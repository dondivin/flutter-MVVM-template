import 'package:equatable/equatable.dart';

class Playlist extends Equatable {
  final String id;
  final String name;
  final List<String> trackPaths;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? coverArtPath;

  const Playlist({
    required this.id,
    required this.name,
    this.trackPaths = const [],
    required this.createdAt,
    required this.updatedAt,
    this.coverArtPath,
  });

  Playlist copyWith({
    String? name,
    List<String>? trackPaths,
    DateTime? updatedAt,
    String? coverArtPath,
  }) {
    return Playlist(
      id: id,
      name: name ?? this.name,
      trackPaths: trackPaths ?? this.trackPaths,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      coverArtPath: coverArtPath ?? this.coverArtPath,
    );
  }

  int get trackCount => trackPaths.length;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'trackPaths': trackPaths,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'coverArtPath': coverArtPath,
    };
  }

  factory Playlist.fromMap(Map<String, dynamic> map) {
    return Playlist(
      id: map['id'] as String,
      name: map['name'] as String,
      trackPaths: List<String>.from(map['trackPaths'] as List? ?? []),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      coverArtPath: map['coverArtPath'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, name, trackPaths, createdAt, updatedAt];
}
