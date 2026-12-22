import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/prayer_settings_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Coordinates {
  const Coordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class LocationTravelCheck {
  const LocationTravelCheck({
    required this.coordinates,
    required this.movedKm,
    required this.cityChanged,
  });

  final Coordinates coordinates;
  final double movedKm;
  final bool cityChanged;
}

class LocationService {
  static const double travelThresholdKm = 20.0;

  /// Calculates Haversine distance in kilometers between two coordinate pairs.
  static double distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degToRad(double deg) => deg * math.pi / 180.0;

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
      await _checkTravelAndSave(position.latitude, position.longitude);
    }
    return position;
  }

  static Future<LocationTravelCheck> _checkTravelAndSave(
    double newLat,
    double newLng,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final prevLat = prefs.getDouble(AppConstants.prefLatitude);
    final prevLng = prefs.getDouble(AppConstants.prefLongitude);

    var movedKm = 0.0;
    var cityChanged = false;
    if (prevLat != null && prevLng != null) {
      movedKm = distanceKm(prevLat, prevLng, newLat, newLng);
      cityChanged = movedKm >= travelThresholdKm;
    }

    final autoUpdate = di.isRegistered<PrayerSettingsService>()
        ? di<PrayerSettingsService>().state.value.travelAutoUpdate
        : true;

    if (autoUpdate || prevLat == null || prevLng == null) {
      await saveCoordinates(newLat, newLng);
      if (cityChanged && di.isRegistered<PrayerSettingsService>()) {
        di<PrayerSettingsService>().setTravelNotice(
          'وضع السفر: تم تحديث مواقيت الصلاة والقبلة تلقائياً لموقعك الجديد (انتقلت ${movedKm.round()} كم)',
        );
      }
    }

    return LocationTravelCheck(
      coordinates: Coordinates(latitude: newLat, longitude: newLng),
      movedKm: movedKm,
      cityChanged: cityChanged,
    );
  }

  static Future<void> saveCoordinates(double latitude, double longitude) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(AppConstants.prefLatitude, latitude);
    await prefs.setDouble(AppConstants.prefLongitude, longitude);
  }

  /// Gets live coordinates, falling back to cached coordinates or Mecca.
  static Future<Coordinates> getCoordinatesOrDefault() async {
    final autoUpdate = di.isRegistered<PrayerSettingsService>()
        ? di<PrayerSettingsService>().state.value.travelAutoUpdate
        : true;

    if (autoUpdate) {
      final position = await getCurrentLocation();
      if (position != null) {
        return Coordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
    }
    return getSavedCoordinates();
  }

  /// Forces an explicit GPS refresh (e.g. from Prayer Settings or Qibla).
  static Future<LocationTravelCheck?> forceRefreshLocation() async {
    final pos = await getCurrentLocation();
    if (pos == null) return null;
    await saveCoordinates(pos.latitude, pos.longitude);
    return LocationTravelCheck(
      coordinates: Coordinates(
        latitude: pos.latitude,
        longitude: pos.longitude,
      ),
      movedKm: 0,
      cityChanged: false,
    );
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
