import 'package:equatable/equatable.dart';

enum MediaType { photo, video, motionPhoto, livePhoto }

extension MediaTypeX on MediaType {
  String toValue() {
    switch (this) {
      case MediaType.photo:
        return 'photo';
      case MediaType.video:
        return 'video';
      case MediaType.motionPhoto:
        return 'motion_photo';
      case MediaType.livePhoto:
        return 'live_photo';
    }
  }

  static MediaType fromValue(String val) {
    switch (val) {
      case 'video':
        return MediaType.video;
      case 'motion_photo':
        return MediaType.motionPhoto;
      case 'live_photo':
        return MediaType.livePhoto;
      case 'photo':
      default:
        return MediaType.photo;
    }
  }
}

class MediaItem extends Equatable {
  final String id;
  final String filePath;
  final String? thumbnailPath;
  final String fileName;
  final MediaType mediaType;
  final String mimeType;
  final int fileSize;
  final int duration; // in ms
  final int width;
  final int height;
  final bool isFavorite;
  final bool isTrashed;
  final DateTime? trashedAt;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MediaItem({
    required this.id,
    required this.filePath,
    this.thumbnailPath,
    required this.fileName,
    required this.mediaType,
    required this.mimeType,
    required this.fileSize,
    this.duration = 0,
    required this.width,
    required this.height,
    this.isFavorite = false,
    this.isTrashed = false,
    this.trashedAt,
    this.description = '',
    required this.createdAt,
    required this.updatedAt,
  });

  MediaItem copyWith({
    String? id,
    String? filePath,
    String? thumbnailPath,
    String? fileName,
    MediaType? mediaType,
    String? mimeType,
    int? fileSize,
    int? duration,
    int? width,
    int? height,
    bool? isFavorite,
    bool? isTrashed,
    DateTime? trashedAt,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MediaItem(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      fileName: fileName ?? this.fileName,
      mediaType: mediaType ?? this.mediaType,
      mimeType: mimeType ?? this.mimeType,
      fileSize: fileSize ?? this.fileSize,
      duration: duration ?? this.duration,
      width: width ?? this.width,
      height: height ?? this.height,
      isFavorite: isFavorite ?? this.isFavorite,
      isTrashed: isTrashed ?? this.isTrashed,
      trashedAt: trashedAt ?? this.trashedAt,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        filePath,
        thumbnailPath,
        fileName,
        mediaType,
        mimeType,
        fileSize,
        duration,
        width,
        height,
        isFavorite,
        isTrashed,
        trashedAt,
        description,
        createdAt,
        updatedAt,
      ];
}
