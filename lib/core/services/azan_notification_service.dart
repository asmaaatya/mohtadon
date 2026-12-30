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
  static bool _timezoneConfigured = false;

  // Bumped to v3 with AudioAttributesUsage.alarm so Android creates a fresh
  // high-priority channel bound to res/raw/azan.mp3.
  static const String _azanFullChannelId = 'mohtadon_azan_sound_v3';
  static const String _azanSilentChannelId = 'mohtadon_azan_silent_v3';
  static const String _azanPreChannelId = 'mohtadon_azan_pre_v3';

  static const NotificationDetails _fullAzanDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _azanFullChannelId,
      'أذان الصلوات الخمس',
      channelDescription: 'تنبيه بصوت الأذان عند دخول وقت الصلاة',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('azan'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      enableVibration: true,
    ),
    iOS: DarwinNotificationDetails(presentSound: true),
  );

  static const NotificationDetails _silentDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _azanSilentChannelId,
      'تنبيه صامت للصلوات',
      channelDescription: 'إشعار هادئ بدون صوت أذان عند دخول وقت الصلاة',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      playSound: false,
      enableVibration: true,
      visibility: NotificationVisibility.public,
    ),
    iOS: DarwinNotificationDetails(presentSound: false),
  );

  static const NotificationDetails _preAlertDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      _azanPreChannelId,
      'تذكير قبل الصلاة (10 دقائق)',
      channelDescription: 'تذكير لطيف قبل دخول وقت الصلاة بـ 10 دقائق',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      visibility: NotificationVisibility.public,
    ),
    iOS: DarwinNotificationDetails(presentSound: true),
  );

  /// Configures `tz.local` to match the device's real UTC offset so scheduled
  /// alarms fire at local prayer times instead of UTC.
  static void configureLocalTimezone([Duration? overrideOffset]) {
    if (!_timezoneConfigured) {
      tz_data.initializeTimeZones();
      _timezoneConfigured = true;
    }

    final targetOffset = overrideOffset ?? DateTime.now().timeZoneOffset;

    // Prefer well-known Middle East / Arab world zones when offset matches.
    const preferredZones = [
      'Africa/Cairo',
      'Asia/Riyadh',
      'Asia/Dubai',
      'Asia/Kuwait',
      'Asia/Qatar',
      'Asia/Amman',
      'Asia/Baghdad',
      'Africa/Casablanca',
      'Africa/Tunis',
      'Africa/Algiers',
      'Europe/Istanbul',
      'Europe/London',
    ];

    for (final zoneName in preferredZones) {
      final loc = tz.timeZoneDatabase.locations[zoneName];
      if (loc != null && loc.currentTimeZone.offset == targetOffset) {
        tz.setLocalLocation(loc);
        return;
      }
    }

    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == targetOffset) {
        tz.setLocalLocation(loc);
        return;
      }
    }
  }

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      configureLocalTimezone();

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
      await androidImpl?.requestExactAlarmsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint('AzanNotificationService init error: $e');
    }
  }

  /// Checks whether Android allows exact alarms (needed for on-time Azan).
  static Future<bool> canScheduleExactAlarms() async {
    if (kIsWeb) return false;
    if (!_initialized) await init();
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await androidImpl?.canScheduleExactNotifications() ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Opens Android's Exact Alarm permission prompt/settings when needed.
  static Future<bool> requestExactAlarmPermission() async {
    if (kIsWeb) return false;
    if (!_initialized) await init();
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.requestNotificationsPermission();
      return await androidImpl?.requestExactAlarmsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<AndroidScheduleMode> _preferredScheduleMode() async {
    try {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final exact = await androidImpl?.canScheduleExactNotifications() ?? false;
      return exact
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (_) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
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

  /// Fires an immediate test Azan notification with sound so the user can
  /// confirm sound & channel permissions work on their device.
  static Future<void> testAzanNow() async {
    if (kIsWeb) return;
    if (!_initialized) await init();
    try {
      await _plugin.show(
        id: 999,
        title: 'اختبار صوت الأذان — مهتدون',
        body: 'حيّ على الصلاة.. الأذان يعمل بشكل صحيح بإذن الله.',
        notificationDetails: _fullAzanDetails,
      );
    } catch (e) {
      debugPrint('AzanNotificationService testAzanNow error: $e');
    }
  }

  /// Schedules a test Azan alarm [delay] from now to verify background exact
  /// alarm delivery (even when the screen is off).
  static Future<void> scheduleTestAzanIn(Duration delay) async {
    if (kIsWeb) return;
    if (!_initialized) await init();
    try {
      configureLocalTimezone();
      final mode = await _preferredScheduleMode();
      final when = tz.TZDateTime.now(tz.local).add(delay);
      await _plugin.zonedSchedule(
        id: 998,
        title: 'اختبار تنبيه الأذان المجدول',
        body: 'نجح التنبيه المجدول! سيؤذن التطبيق في أوقات الصلاة بدقة.',
        scheduledDate: when,
        notificationDetails: _fullAzanDetails,
        androidScheduleMode: mode,
      );
    } catch (e) {
      debugPrint('AzanNotificationService scheduleTestAzanIn error: $e');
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
      configureLocalTimezone();
      await cancelAll();
      final now = DateTime.now();
      final scheduleMode = await _preferredScheduleMode();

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

      for (final prayer in prayers) {
        final mode = settingsState.modeFor(prayer.key);
        if (mode == PrayerAlertMode.off) continue;

        final prayerDate = AppConstants.parsePrayerTime(prayer.raw, now);
        if (prayerDate == null) continue;

        final scheduled = prayerDate.isAfter(now)
            ? prayerDate
            : prayerDate.add(const Duration(days: 1));

        final mainDetails = mode == PrayerAlertMode.silent
            ? _silentDetails
            : _fullAzanDetails;

        final tzScheduled = tz.TZDateTime(
          tz.local,
          scheduled.year,
          scheduled.month,
          scheduled.day,
          scheduled.hour,
          scheduled.minute,
        );

        await _plugin.zonedSchedule(
          id: prayer.id,
          title: 'حان الآن موعد صلاة ${prayer.name}',
          body: mode == PrayerAlertMode.silent
              ? 'تنبيه صامت — حيّ على الصلاة.'
              : 'حيّ على الصلاة.. حافظ على صلاتك في وقتها.',
          scheduledDate: tzScheduled,
          notificationDetails: mainDetails,
          androidScheduleMode: scheduleMode,
          matchDateTimeComponents: DateTimeComponents.time,
        );

        if (mode == PrayerAlertMode.preAlert) {
          var preTime = prayerDate.subtract(const Duration(minutes: 10));
          if (!preTime.isAfter(now)) {
            preTime = preTime.add(const Duration(days: 1));
          }
          final tzPre = tz.TZDateTime(
            tz.local,
            preTime.year,
            preTime.month,
            preTime.day,
            preTime.hour,
            preTime.minute,
          );
          await _plugin.zonedSchedule(
            id: prayer.preId,
            title: 'تبقّى 10 دقائق على صلاة ${prayer.name}',
            body: 'استعد للوضوء والصلاة بارك الله فيك.',
            scheduledDate: tzPre,
            notificationDetails: _preAlertDetails,
            androidScheduleMode: scheduleMode,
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
      configureLocalTimezone();
      await cancelWirdReminder();
      final now = DateTime.now();
      var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      final tzTime = tz.TZDateTime(
        tz.local,
        scheduled.year,
        scheduled.month,
        scheduled.day,
        scheduled.hour,
        scheduled.minute,
      );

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
      configureLocalTimezone();
      final now = DateTime.now();
      var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      final tzTime = tz.TZDateTime(
        tz.local,
        scheduled.year,
        scheduled.month,
        scheduled.day,
        scheduled.hour,
        scheduled.minute,
      );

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
      configureLocalTimezone();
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
        scheduledDate: tz.TZDateTime(
          tz.local,
          nextSundayEve.year,
          nextSundayEve.month,
          nextSundayEve.day,
          nextSundayEve.hour,
          nextSundayEve.minute,
        ),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );

      final nextWednesdayEve = _nextWeekdayTime(DateTime.wednesday, 20, 0);
      await _plugin.zonedSchedule(
        id: _wednesdayEveForThursdayId,
        title: 'تذكير بسُنّة صيام الخميس غداً',
        body: 'صيام يوم في سبيل الله يباعد الله به عن النار سبعين خريفاً.',
        scheduledDate: tz.TZDateTime(
          tz.local,
          nextWednesdayEve.year,
          nextWednesdayEve.month,
          nextWednesdayEve.day,
          nextWednesdayEve.hour,
          nextWednesdayEve.minute,
        ),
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
      configureLocalTimezone();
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
        scheduledDate: tz.TZDateTime(
          tz.local,
          eveDateTime.year,
          eveDateTime.month,
          eveDateTime.day,
          eveDateTime.hour,
          eveDateTime.minute,
        ),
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
