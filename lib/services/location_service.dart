import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

/// Handles raw GPS tracking, permissions, and offline location formatting.
class LocationService {
  /// Checks and requests location permissions. Returns true if granted.
  Future<bool> requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  /// Gets current high-accuracy GPS coordinates.
  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await requestLocationPermission();
      if (!hasPermission) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (e) {
      // Fallback to last known position if current fix times out
      return await Geolocator.getLastKnownPosition();
    }
  }

  /// Performs local reverse geocoding (Lat/Lng -> Street Address).
  /// Returns a clean address string or raw coordinates if offline/unavailable.
  Future<String> getReadableAddress(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final street = place.street ?? place.thoroughfare ?? '';
        final locality = place.locality ?? place.subLocality ?? '';
        
        if (street.isNotEmpty && locality.isNotEmpty) {
          return "$street, $locality";
        } else if (locality.isNotEmpty) {
          return locality;
        }
      }
    } catch (_) {
      // Offline fallback: geocoding lookup failed
    }
    return "GPS: ${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}";
  }

  /// Constructs a zero-dependency Google Maps URL string.
  String generateGoogleMapsUrl(double latitude, double longitude) {
    return "https://maps.google.com/?q=$latitude,$longitude";
  }
}
