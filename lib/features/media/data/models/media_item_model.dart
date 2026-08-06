import '../../domain/entities/media_item.dart';

class MediaItemModel extends MediaItem {
  const MediaItemModel({
    required super.id,
    required super.filePath,
    super.thumbnailPath,
    required super.fileName,
    required super.mediaType,
    required super.mimeType,
    required super.fileSize,
    super.duration,
    required super.width,
    required super.height,
    super.isFavorite,
    super.isTrashed,
    super.trashedAt,
    super.description,
    required super.createdAt,
    required super.updatedAt,
  });

  factory MediaItemModel.fromJson(Map<String, dynamic> json) {
    return MediaItemModel(
      id: json['id'] as String,
      filePath: json['file_path'] as String,
      thumbnailPath: json['thumbnail_path'] as String?,
      fileName: json['file_name'] as String,
      mediaType: MediaTypeX.fromValue(json['media_type'] as String),
      mimeType: json['mime_type'] as String,
      fileSize: json['file_size'] as int,
      duration: (json['duration'] as int?) ?? 0,
      width: json['width'] as int,
      height: json['height'] as int,
      isFavorite: (json['is_favorite'] as int?) == 1,
      isTrashed: (json['is_trashed'] as int?) == 1,
      trashedAt: json['trashed_at'] != null
          ? DateTime.parse(json['trashed_at'] as String)
          : null,
      description: (json['description'] as String?) ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file_path': filePath,
      'thumbnail_path': thumbnailPath,
      'file_name': fileName,
      'media_type': mediaType.toValue(),
      'mime_type': mimeType,
      'file_size': fileSize,
      'duration': duration,
      'width': width,
      'height': height,
      'is_favorite': isFavorite ? 1 : 0,
      'is_trashed': isTrashed ? 1 : 0,
      'trashed_at': trashedAt?.toIso8601String(),
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory MediaItemModel.fromEntity(MediaItem entity) {
    return MediaItemModel(
      id: entity.id,
      filePath: entity.filePath,
      thumbnailPath: entity.thumbnailPath,
      fileName: entity.fileName,
      mediaType: entity.mediaType,
      mimeType: entity.mimeType,
      fileSize: entity.fileSize,
      duration: entity.duration,
      width: entity.width,
      height: entity.height,
      isFavorite: entity.isFavorite,
      isTrashed: entity.isTrashed,
      trashedAt: entity.trashedAt,
      description: entity.description,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
