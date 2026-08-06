import '../../domain/entities/media_metadata.dart';

class MediaMetadataModel extends MediaMetadata {
  const MediaMetadataModel({
    super.id,
    required super.mediaId,
    required super.dayName,
    required super.dateFormatted,
    required super.timeFormatted,
    super.latitude,
    super.longitude,
    super.address,
    super.city,
    super.province,
    super.cameraMake,
    super.cameraModel,
  });

  factory MediaMetadataModel.fromJson(Map<String, dynamic> json) {
    return MediaMetadataModel(
      id: json['id'] as int?,
      mediaId: json['media_id'] as String,
      dayName: json['day_name'] as String,
      dateFormatted: json['date_formatted'] as String,
      timeFormatted: json['time_formatted'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      address: json['address'] as String?,
      city: json['city'] as String?,
      province: json['province'] as String?,
      cameraMake: json['camera_make'] as String?,
      cameraModel: json['camera_model'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'media_id': mediaId,
      'day_name': dayName,
      'date_formatted': dateFormatted,
      'time_formatted': timeFormatted,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'city': city,
      'province': province,
      'camera_make': cameraMake,
      'camera_model': cameraModel,
    };
  }

  factory MediaMetadataModel.fromEntity(MediaMetadata entity) {
    return MediaMetadataModel(
      id: entity.id,
      mediaId: entity.mediaId,
      dayName: entity.dayName,
      dateFormatted: entity.dateFormatted,
      timeFormatted: entity.timeFormatted,
      latitude: entity.latitude,
      longitude: entity.longitude,
      address: entity.address,
      city: entity.city,
      province: entity.province,
      cameraMake: entity.cameraMake,
      cameraModel: entity.cameraModel,
    );
  }
}
