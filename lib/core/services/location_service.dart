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
  static const Duration _sessionCacheTtl = Duration(minutes: 5);

  static Future<Position?>? _inFlightLocation;
  static Coordinates? _sessionCoordinates;
  static DateTime? _sessionCoordinatesAt;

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
  /// Concurrent calls share the same in-flight future so simultaneous screen
  /// initializations never trigger `PermissionRequestInProgressException`.
  static Future<Position?> getCurrentLocation() {
    final existing = _inFlightLocation;
    if (existing != null) return existing;

    final future = _fetchCurrentLocationInternal();
    _inFlightLocation = future;
    future.whenComplete(() {
      if (identical(_inFlightLocation, future)) {
        _inFlightLocation = null;
      }
    });
    return future;
  }

  static Future<Position?> _fetchCurrentLocationInternal() async {
    try {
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
        try {
          position = await Geolocator.getLastKnownPosition();
        } catch (_) {
          position = null;
        }
      }

      if (position != null) {
        await _checkTravelAndSave(position.latitude, position.longitude);
        _sessionCoordinates = Coordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        );
        _sessionCoordinatesAt = DateTime.now();
      }
      return position;
    } catch (_) {
      return null;
    }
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
    _sessionCoordinates = Coordinates(latitude: latitude, longitude: longitude);
    _sessionCoordinatesAt = DateTime.now();
  }

  /// Gets live coordinates (using a short-lived session cache to avoid repeated
  /// GPS waits), falling back to saved coordinates or Mecca.
  static Future<Coordinates> getCoordinatesOrDefault({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        _sessionCoordinates != null &&
        _sessionCoordinatesAt != null &&
        DateTime.now().difference(_sessionCoordinatesAt!) < _sessionCacheTtl) {
      return _sessionCoordinates!;
    }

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
    final saved = await getSavedCoordinates();
    _sessionCoordinates = saved;
    _sessionCoordinatesAt = DateTime.now();
    return saved;
  }

  /// Forces an explicit GPS refresh (e.g. from Prayer Settings or Qibla).
  static Future<LocationTravelCheck?> forceRefreshLocation() async {
    _sessionCoordinates = null;
    _sessionCoordinatesAt = null;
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
