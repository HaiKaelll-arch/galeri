import '../utils/location_helper.dart';

/// GeocodingService: Service latar belakang untuk reverse geocoding GPS Lat/Long
class GeocodingService {
  Future<LocationResult> getAddress(double lat, double lng) {
    return LocationHelper.reverseGeocode(lat, lng);
  }
}
