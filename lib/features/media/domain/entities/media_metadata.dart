import 'package:equatable/equatable.dart';

class MediaMetadata extends Equatable {
  final int? id;
  final String mediaId;
  final String dayName;
  final String dateFormatted;
  final String timeFormatted;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String? city;
  final String? province;
  final String? cameraMake;
  final String? cameraModel;

  const MediaMetadata({
    this.id,
    required this.mediaId,
    required this.dayName,
    required this.dateFormatted,
    required this.timeFormatted,
    this.latitude,
    this.longitude,
    this.address,
    this.city,
    this.province,
    this.cameraMake,
    this.cameraModel,
  });

  bool get hasLocation => latitude != null && longitude != null;

  String get locationString {
    if (!hasLocation) return 'Lokasi Tidak Tersedia';
    final parts = [city, province].where((s) => s != null && s.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(', ');
    return '${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}';
  }

  @override
  List<Object?> get props => [
        id,
        mediaId,
        dayName,
        dateFormatted,
        timeFormatted,
        latitude,
        longitude,
        address,
        city,
        province,
        cameraMake,
        cameraModel,
      ];
}
