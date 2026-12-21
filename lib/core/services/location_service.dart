import 'package:geolocator/geolocator.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Coordinates {
  const Coordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class LocationService {
  /// Returns the current location (and caches it) or null if unavailable.
  static Future<Position?> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
    } catch (_) {
      position = await Geolocator.getLastKnownPosition();
    }

    if (position != null) {
      await saveCoordinates(position.latitude, position.longitude);
    }
    return position;
  }

  static Future<void> saveCoordinates(double latitude, double longitude) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(AppConstants.prefLatitude, latitude);
    await prefs.setDouble(AppConstants.prefLongitude, longitude);
  }

  /// Gets live coordinates, falling back to cached coordinates or Mecca.
  static Future<Coordinates> getCoordinatesOrDefault() async {
    final position = await getCurrentLocation();
    if (position != null) {
      return Coordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    }
    return getSavedCoordinates();
  }

  static Future<Coordinates> getSavedCoordinates() async {
    final prefs = await SharedPreferences.getInstance();
    final lat =
        prefs.getDouble(AppConstants.prefLatitude) ??
        AppConstants.defaultLatitude;
    final lng =
        prefs.getDouble(AppConstants.prefLongitude) ??
        AppConstants.defaultLongitude;
    return Coordinates(latitude: lat, longitude: lng);
  }
}
