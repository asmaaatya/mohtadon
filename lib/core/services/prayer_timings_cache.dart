import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:mohtadon/features/home/domain/use_cases/get_day_prayer_times_use_case.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight in-memory + SharedPreferences cache for daily prayer timings.
/// Shared between HomeCubit and PrayerTrackerCubit so switching to the Prayer
/// Tracker tab is instant once today's timings are fetched and still works
/// offline when cached.
class PrayerTimingsCache {
  PrayerTimingsCache._();

  static const String _prefPrefix = 'prayer_timings_cache_v1_';
  static final Map<String, GetDayPrayerTimesResponse> _memory = {};

  static String _keyFor(DateTime date, double lat, double lng) {
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    final latKey = lat.toStringAsFixed(2);
    final lngKey = lng.toStringAsFixed(2);
    return '${dateKey}_${latKey}_$lngKey';
  }

  static Future<void> save({
    required DateTime date,
    required double latitude,
    required double longitude,
    required GetDayPrayerTimesResponse timings,
  }) async {
    if (timings.fajr.isEmpty || timings.isha.isEmpty) return;
    final key = _keyFor(date, latitude, longitude);
    _memory[key] = timings;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_prefPrefix$key',
        jsonEncode({
          'timings': {
            'Fajr': timings.fajr,
            'Dhuhr': timings.dhuhr,
            'Asr': timings.asr,
            'Maghrib': timings.maghrib,
            'Isha': timings.isha,
          },
        }),
      );
    } catch (_) {
      // Non-fatal: in-memory cache is still populated.
    }
  }

  static Future<GetDayPrayerTimesResponse?> load({
    required DateTime date,
    required double latitude,
    required double longitude,
  }) async {
    final key = _keyFor(date, latitude, longitude);
    final mem = _memory[key];
    if (mem != null) return mem;

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_prefPrefix$key');
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final parsed = GetDayPrayerTimesResponse.fromJson(decoded);
        if (parsed.fajr.isNotEmpty && parsed.isha.isNotEmpty) {
          _memory[key] = parsed;
          return parsed;
        }
      }
    } catch (_) {
      // Ignore corrupt cache entries.
    }
    return null;
  }

  /// Clears only the in-memory cache (useful in unit tests).
  static void clearMemory() {
    _memory.clear();
  }
}
