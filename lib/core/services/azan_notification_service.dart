import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/prayer_settings_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/features/home/domain/use_cases/get_day_prayer_times_use_case.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class AzanNotificationService {
  AzanNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static const String _azanFullChannelId = 'mohtadon_azan_sound_v2';
  static const String _azanSilentChannelId = 'mohtadon_azan_silent_v2';
  static const String _azanPreChannelId = 'mohtadon_azan_pre_v2';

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

      final settingsState = di.isRegistered<PrayerSettingsService>()
          ? di<PrayerSettingsService>().state.value
          : const PrayerSettingsState();

      final prayers =
          <({int id, int preId, String key, String name, String raw})>[
            (
              id: 101,
              preId: 111,
              key: 'fajr',
              name: 'الفجر',
              raw: timings.fajr,
            ),
            (
              id: 102,
              preId: 112,
              key: 'dhuhr',
              name: 'الظهر',
              raw: timings.dhuhr,
            ),
            (id: 103, preId: 113, key: 'asr', name: 'العصر', raw: timings.asr),
            (
              id: 104,
              preId: 114,
              key: 'maghrib',
              name: 'المغرب',
              raw: timings.maghrib,
            ),
            (
              id: 105,
              preId: 115,
              key: 'isha',
              name: 'العشاء',
              raw: timings.isha,
            ),
          ];

      const fullAzanDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          _azanFullChannelId,
          'أذان الصلوات الخمس',
          channelDescription: 'تنبيه بصوت الأذان عند دخول وقت الصلاة',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('azan'),
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );

      const silentDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          _azanSilentChannelId,
          'تنبيه صامت للصلوات',
          channelDescription: 'إشعار هادئ بدون صوت أذان عند دخول وقت الصلاة',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          playSound: false,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(presentSound: false),
      );

      const preAlertDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          _azanPreChannelId,
          'تذكير قبل الصلاة (10 دقائق)',
          channelDescription: 'تذكير لطيف قبل دخول وقت الصلاة بـ 10 دقائق',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );

      for (final prayer in prayers) {
        final mode = settingsState.modeFor(prayer.key);
        if (mode == PrayerAlertMode.off) continue;

        final prayerDate = AppConstants.parsePrayerTime(prayer.raw, now);
        if (prayerDate == null) continue;

        final scheduled = prayerDate.isAfter(now)
            ? prayerDate
            : prayerDate.add(const Duration(days: 1));

        final mainDetails = mode == PrayerAlertMode.silent
            ? silentDetails
            : fullAzanDetails;

        await _plugin.zonedSchedule(
          id: prayer.id,
          title: 'حان الآن موعد صلاة ${prayer.name}',
          body: mode == PrayerAlertMode.silent
              ? 'تنبيه صامت — حيّ على الصلاة.'
              : 'حيّ على الصلاة.. حافظ على صلاتك في وقتها.',
          scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
          notificationDetails: mainDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );

        if (mode == PrayerAlertMode.preAlert) {
          var preTime = prayerDate.subtract(const Duration(minutes: 10));
          if (!preTime.isAfter(now)) {
            preTime = preTime.add(const Duration(days: 1));
          }
          await _plugin.zonedSchedule(
            id: prayer.preId,
            title: 'تبقّى 10 دقائق على صلاة ${prayer.name}',
            body: 'استعد للوضوء والصلاة بارك الله فيك.',
            scheduledDate: tz.TZDateTime.from(preTime, tz.local),
            notificationDetails: preAlertDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
          );
        }
      }
    } catch (e) {
      debugPrint('AzanNotificationService schedule error: $e');
    }
  }

  static Future<void> cancelAll() async {
    if (kIsWeb) return;
    try {
      for (final id in [101, 102, 103, 104, 105, 111, 112, 113, 114, 115]) {
        await _plugin.cancel(id: id);
      }
    } catch (e) {
      debugPrint('AzanNotificationService cancel error: $e');
    }
  }

  static const int _wirdNotificationId = 201;

  static Future<void> scheduleWirdReminder({
    required int hour,
    required int minute,
    required int dailyPages,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }
    try {
      await cancelWirdReminder();
      final now = DateTime.now();
      var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      final tzTime = tz.TZDateTime.from(scheduled, tz.local);

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'mohtadon_wird_channel',
          'الورد اليومي للقرآن',
          channelDescription: 'تذكير يومي بقراءة الورد القرآني',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );

      await _plugin.zonedSchedule(
        id: _wirdNotificationId,
        title: 'حان وقت وردك اليومي من القرآن',
        body: 'وردك اليومي $dailyPages صفحة — بارك الله في وقتك وتلاوتك.',
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('AzanNotificationService scheduleWirdReminder error: $e');
    }
  }

  static Future<void> cancelWirdReminder() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: _wirdNotificationId);
    } catch (e) {
      debugPrint('AzanNotificationService cancelWirdReminder error: $e');
    }
  }

  static int _azkarNotificationId(AzkarSlot slot) {
    return switch (slot) {
      AzkarSlot.morning => 301,
      AzkarSlot.evening => 302,
      AzkarSlot.sleep => 303,
    };
  }

  static Future<void> scheduleAzkarSlotReminder({
    required AzkarSlot slot,
    required int hour,
    required int minute,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }
    try {
      final now = DateTime.now();
      var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      final tzTime = tz.TZDateTime.from(scheduled, tz.local);

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'mohtadon_azkar_channel',
          'تذكير الأذكار اليومية',
          channelDescription: 'تنبيهات أذكار الصباح والمساء والنوم',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );

      final title = DailyHabitsService.slotTitle(slot);
      final body = DailyHabitsService.slotSubtitle(slot);

      await _plugin.zonedSchedule(
        id: _azkarNotificationId(slot),
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('AzanNotificationService scheduleAzkarSlotReminder error: $e');
    }
  }

  static Future<void> cancelAzkarSlotReminder(AzkarSlot slot) async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: _azkarNotificationId(slot));
    } catch (e) {
      debugPrint('AzanNotificationService cancelAzkarSlotReminder error: $e');
    }
  }

  static Future<void> cancelAllAzkarReminders() async {
    for (final slot in AzkarSlot.values) {
      await cancelAzkarSlotReminder(slot);
    }
  }

  // Seasonal Sunnah Fasting Reminders (Monday/Thursday & White Days)
  static const int _sundayEveForMondayId = 401;
  static const int _wednesdayEveForThursdayId = 402;
  static const int _whiteDaysId = 403;

  static Future<void> scheduleMondayThursdayReminders() async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'mohtadon_seasonal_channel',
          'تنبيهات الصيام والمواسم',
          channelDescription: 'تذكير بصيام الإثنين والخميس والأيام البيض',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );

      final nextSundayEve = _nextWeekdayTime(DateTime.sunday, 20, 0);
      await _plugin.zonedSchedule(
        id: _sundayEveForMondayId,
        title: 'تذكير بسُنّة صيام الإثنين غداً',
        body: 'تُعرض الأعمال يوم الإثنين والخميس — انوِ الصيام وتقبل الله منك.',
        scheduledDate: tz.TZDateTime.from(nextSundayEve, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );

      final nextWednesdayEve = _nextWeekdayTime(DateTime.wednesday, 20, 0);
      await _plugin.zonedSchedule(
        id: _wednesdayEveForThursdayId,
        title: 'تذكير بسُنّة صيام الخميس غداً',
        body: 'صيام يوم في سبيل الله يباعد الله به عن النار سبعين خريفاً.',
        scheduledDate: tz.TZDateTime.from(nextWednesdayEve, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e) {
      debugPrint(
        'AzanNotificationService scheduleMondayThursdayReminders error: $e',
      );
    }
  }

  static Future<void> cancelMondayThursdayReminders() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: _sundayEveForMondayId);
      await _plugin.cancel(id: _wednesdayEveForThursdayId);
    } catch (e) {
      debugPrint(
        'AzanNotificationService cancelMondayThursdayReminders error: $e',
      );
    }
  }

  static Future<void> scheduleWhiteDaysReminder(DateTime eveDateTime) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await init();
    }
    try {
      final now = DateTime.now();
      if (!eveDateTime.isAfter(now)) return;
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'mohtadon_seasonal_channel',
          'تنبيهات الصيام والمواسم',
          channelDescription: 'تذكير بصيام الإثنين والخميس والأيام البيض',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(presentSound: true),
      );
      await _plugin.zonedSchedule(
        id: _whiteDaysId,
        title: 'غداً تبدأ الأيام البيض (13، 14، 15 هـ)',
        body: 'صيام ثلاثة أيام من كل شهر يعدل صيام الدهر كله.',
        scheduledDate: tz.TZDateTime.from(eveDateTime, tz.local),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('AzanNotificationService scheduleWhiteDaysReminder error: $e');
    }
  }

  static Future<void> cancelWhiteDaysReminder() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: _whiteDaysId);
    } catch (e) {
      debugPrint('AzanNotificationService cancelWhiteDaysReminder error: $e');
    }
  }

  static DateTime _nextWeekdayTime(int weekday, int hour, int minute) {
    final now = DateTime.now();
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);
    while (candidate.weekday != weekday || !candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }
}
