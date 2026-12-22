import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:mohtadon/core/services/azan_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SeasonalToolsState extends Equatable {
  const SeasonalToolsState({
    this.mondayThursdayEnabled = false,
    this.whiteDaysEnabled = false,
    this.ramadanModeEnabled = false,
  });

  factory SeasonalToolsState.fromJson(Map<String, dynamic> json) {
    return SeasonalToolsState(
      mondayThursdayEnabled: json['mondayThursdayEnabled'] == true,
      whiteDaysEnabled: json['whiteDaysEnabled'] == true,
      ramadanModeEnabled: json['ramadanModeEnabled'] == true,
    );
  }

  final bool mondayThursdayEnabled;
  final bool whiteDaysEnabled;
  final bool ramadanModeEnabled;

  Map<String, dynamic> toJson() => {
    'mondayThursdayEnabled': mondayThursdayEnabled,
    'whiteDaysEnabled': whiteDaysEnabled,
    'ramadanModeEnabled': ramadanModeEnabled,
  };

  SeasonalToolsState copyWith({
    bool? mondayThursdayEnabled,
    bool? whiteDaysEnabled,
    bool? ramadanModeEnabled,
  }) {
    return SeasonalToolsState(
      mondayThursdayEnabled:
          mondayThursdayEnabled ?? this.mondayThursdayEnabled,
      whiteDaysEnabled: whiteDaysEnabled ?? this.whiteDaysEnabled,
      ramadanModeEnabled: ramadanModeEnabled ?? this.ramadanModeEnabled,
    );
  }

  @override
  List<Object?> get props => [
    mondayThursdayEnabled,
    whiteDaysEnabled,
    ramadanModeEnabled,
  ];
}

class SeasonalToolsService {
  static const String _prefKey = 'seasonal_tools_v1';

  static const String laylatAlQadrDuaa =
      'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي';

  final ValueNotifier<SeasonalToolsState> state = ValueNotifier(
    const SeasonalToolsState(),
  );

  bool _loaded = false;

  Future<void> init() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        state.value = SeasonalToolsState.fromJson(decoded);
      } catch (_) {
        state.value = const SeasonalToolsState();
      }
    }
    _loaded = true;
    await _syncNotifications();
  }

  Future<void> setMondayThursdayEnabled(bool enabled) async {
    await _persist(state.value.copyWith(mondayThursdayEnabled: enabled));
    await _syncNotifications();
  }

  Future<void> setWhiteDaysEnabled(bool enabled) async {
    await _persist(state.value.copyWith(whiteDaysEnabled: enabled));
    await _syncNotifications();
  }

  Future<void> setRamadanModeEnabled(bool enabled) async {
    await _persist(state.value.copyWith(ramadanModeEnabled: enabled));
  }

  /// Returns true when the given Gregorian date falls on Hijri 13, 14, or 15.
  static bool isWhiteDay(DateTime date) {
    final hijri = HijriCalendar.fromDate(date);
    return hijri.hDay >= 13 && hijri.hDay <= 15;
  }

  /// Returns true when the given date is inside Hijri month 9 (Ramadan).
  static bool isRamadan(DateTime date) {
    final hijri = HijriCalendar.fromDate(date);
    return hijri.hMonth == 9;
  }

  /// Returns true during the Last 10 Nights of Ramadan (21–30 Ramadan).
  static bool isLastTenNights(DateTime date) {
    final hijri = HijriCalendar.fromDate(date);
    return hijri.hMonth == 9 && hijri.hDay >= 21;
  }

  /// Days remaining until the next 1st of Ramadan (0 if already in Ramadan).
  static int daysUntilRamadan(DateTime date) {
    final hijri = HijriCalendar.fromDate(date);
    if (hijri.hMonth == 9) return 0;
    final targetYear = hijri.hMonth < 9 ? hijri.hYear : hijri.hYear + 1;
    final ramadanStart = HijriCalendar().hijriToGregorian(targetYear, 9, 1);
    final diff = ramadanStart
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Computes the next Gregorian date for the evening before White Days (12th Hijri at 20:00).
  static DateTime nextWhiteDaysEve(DateTime now) {
    final hijri = HijriCalendar.fromDate(now);
    var targetYear = hijri.hYear;
    var targetMonth = hijri.hMonth;
    if (hijri.hDay >= 13) {
      targetMonth++;
      if (targetMonth > 12) {
        targetMonth = 1;
        targetYear++;
      }
    }
    final eve = HijriCalendar().hijriToGregorian(targetYear, targetMonth, 12);
    return DateTime(eve.year, eve.month, eve.day, 20, 0);
  }

  /// Returns a friendly Sunnah fasting reminder label for [date] if applicable.
  String? todayFastingLabel(DateTime date) {
    final s = state.value;
    if (s.whiteDaysEnabled && isWhiteDay(date)) {
      final h = HijriCalendar.fromDate(date);
      return 'اليوم من الأيام البيض (${h.hDay} هـ) — صيامها كصيام الدهر';
    }
    if (s.mondayThursdayEnabled &&
        (date.weekday == DateTime.monday ||
            date.weekday == DateTime.thursday)) {
      final dayName = date.weekday == DateTime.monday ? 'الإثنين' : 'الخميس';
      return 'سُنّة اليوم: صيام يوم $dayName — تُعرض فيه الأعمال';
    }
    return null;
  }

  Future<void> _syncNotifications() async {
    final s = state.value;
    if (s.mondayThursdayEnabled) {
      await AzanNotificationService.scheduleMondayThursdayReminders();
    } else {
      await AzanNotificationService.cancelMondayThursdayReminders();
    }

    if (s.whiteDaysEnabled) {
      final eve = nextWhiteDaysEve(DateTime.now());
      await AzanNotificationService.scheduleWhiteDaysReminder(eve);
    } else {
      await AzanNotificationService.cancelWhiteDaysReminder();
    }
  }

  Future<void> _persist(SeasonalToolsState next) async {
    state.value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(next.toJson()));
  }
}
