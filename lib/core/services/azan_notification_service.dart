import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/features/home/domain/use_cases/get_day_prayer_times_use_case.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class AzanNotificationService {
  AzanNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const String _channelId = 'mohtadon_azan_channel';
  static const String _channelName = 'مواقيت الصلاة والأذان';
  static const String _channelDesc = 'تنبيهات أوقات الصلوات الخمس';

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();

      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );

      await _plugin.initialize(settings: settings);

      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.requestNotificationsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint('AzanNotificationService init error: $e');
    }
  }

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.prefAzanEnabled) ?? true;
  }

  static Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefAzanEnabled, enabled);
    if (!enabled) {
      await cancelAll();
    }
  }

  static Future<void> scheduleDailyPrayers(
    GetDayPrayerTimesResponse timings,
  ) async {
    if (kIsWeb) return;
    if (!await isEnabled()) return;
    if (!_initialized) {
      await init();
    }

    try {
      await cancelAll();
      final now = DateTime.now();

      final prayers = <int, MapEntry<String, String>>{
        101: MapEntry('الفجر', timings.fajr),
        102: MapEntry('الظهر', timings.dhuhr),
        103: MapEntry('العصر', timings.asr),
        104: MapEntry('المغرب', timings.maghrib),
        105: MapEntry('العشاء', timings.isha),
      };

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );

      for (final entry in prayers.entries) {
        final prayerDate = AppConstants.parsePrayerTime(entry.value.value, now);
        if (prayerDate == null) continue;

        final scheduled = prayerDate.isAfter(now)
            ? prayerDate
            : prayerDate.add(const Duration(days: 1));
        final tzTime = tz.TZDateTime.from(scheduled, tz.local);

        await _plugin.zonedSchedule(
          id: entry.key,
          title: 'حان الآن موعد صلاة ${entry.value.key}',
          body: 'حيّ على الصلاة.. حافظ على صلاتك في وقتها.',
          scheduledDate: tzTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (e) {
      debugPrint('AzanNotificationService schedule error: $e');
    }
  }

  static Future<void> cancelAll() async {
    if (kIsWeb) return;
    try {
      for (final id in [101, 102, 103, 104, 105]) {
        await _plugin.cancel(id: id);
      }
    } catch (e) {
      debugPrint('AzanNotificationService cancel error: $e');
    }
  }
}
