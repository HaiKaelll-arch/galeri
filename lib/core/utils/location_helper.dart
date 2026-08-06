import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';

class LocationResult {
  final String? address;
  final String? city;
  final String? province;

  LocationResult({this.address, this.city, this.province});
}

class LocationHelper {
  static Future<LocationResult> reverseGeocode(
      double latitude, double longitude) async {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return LocationResult();
    }

    try {
      final List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final street = place.street ?? place.name ?? '';
        final subLocality = place.subLocality ?? '';
        final locality = place.locality ?? place.subAdministrativeArea ?? '';
        final administrativeArea = place.administrativeArea ?? '';

        final fullAddress =
            [street, subLocality].where((s) => s.isNotEmpty).join(', ');

        return LocationResult(
          address: fullAddress.isNotEmpty ? fullAddress : null,
          city: locality.isNotEmpty ? locality : null,
          province: administrativeArea.isNotEmpty ? administrativeArea : null,
        );
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }

    return LocationResult();
  }
}
