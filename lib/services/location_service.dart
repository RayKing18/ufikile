import 'package:geolocator/geolocator.dart';

class LocationService {
  static Future<String> getFastLocationUrl() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return "GPS Disabled on device";

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return "GPS Permission Denied";
      }

      // 1. Try fast last-known position first (0ms delay)
      Position? lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null) {
        return buildGoogleMapsUrl(lastPos.latitude, lastPos.longitude);
      }

      // 2. Fallback to quick current position with a strict 3-second timeout
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 3),
      );
      return buildGoogleMapsUrl(pos.latitude, pos.longitude);
    } catch (_) {
      return "Location pending satellite lock...";
    }
  }

  static String buildGoogleMapsUrl(double latitude, double longitude) {
    return 'http://maps.google.com/?q=$latitude,$longitude';
  }
}
