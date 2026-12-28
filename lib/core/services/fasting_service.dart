import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FastingType { qada, sunnah, ramadan, voluntary }

class UpcomingSunnahDay {
  const UpcomingSunnahDay({
    required this.date,
    required this.hijriLabel,
    required this.occasion,
    required this.isWhiteDay,
  });

  final DateTime date;
  final String hijriLabel;
  final String occasion;
  final bool isWhiteDay;
}

class FastingUndoSnapshot {
  const FastingUndoSnapshot({
    required this.fastedDays,
    required this.qadaRemaining,
    required this.qadaCompletedTotal,
    required this.description,
  });

  final Map<String, FastingType> fastedDays;
  final int qadaRemaining;
  final int qadaCompletedTotal;
  final String description;
}

class FastingState extends Equatable {
  const FastingState({
    this.fastedDays = const {},
    this.qadaRemaining = 0,
    this.qadaCompletedTotal = 0,
    this.lastUndo,
  });

  /// Map of dateKey (`yyyy-MM-dd`) -> [FastingType].
  final Map<String, FastingType> fastedDays;
  final int qadaRemaining;
  final int qadaCompletedTotal;
  final FastingUndoSnapshot? lastUndo;

  int get totalQadaPlanned => qadaRemaining + qadaCompletedTotal;

  double get qadaProgress {
    final total = totalQadaPlanned;
    if (total <= 0) return 0;
    return (qadaCompletedTotal / total).clamp(0.0, 1.0);
  }

  FastingType? fastingTypeForDate(DateTime date) =>
      fastedDays[FastingService.dateKeyOf(date)];

  bool isFastingDate(DateTime date) => fastingTypeForDate(date) != null;

  bool get isFastingToday => isFastingDate(DateTime.now());

  FastingType? get todayFastingType => fastingTypeForDate(DateTime.now());

  int fastedCountInMonth(DateTime anchor) {
    final prefix = DateFormat('yyyy-MM-').format(anchor);
    return fastedDays.keys.where((k) => k.startsWith(prefix)).length;
  }

  int fastedCountInYear(int year) {
    final prefix = '$year-';
    return fastedDays.keys.where((k) => k.startsWith(prefix)).length;
  }

  int shawwalFastedCount(int hijriYear) {
    var count = 0;
    for (final key in fastedDays.keys) {
      final parsed = DateTime.tryParse(key);
      if (parsed == null) continue;
      final h = HijriCalendar.fromDate(parsed);
      if (h.hYear == hijriYear && h.hMonth == 10 && h.hDay >= 2) {
        count++;
      }
    }
    return count;
  }

  FastingState copyWith({
    Map<String, FastingType>? fastedDays,
    int? qadaRemaining,
    int? qadaCompletedTotal,
    FastingUndoSnapshot? lastUndo,
    bool clearUndo = false,
  }) {
    return FastingState(
      fastedDays: fastedDays ?? this.fastedDays,
      qadaRemaining: qadaRemaining ?? this.qadaRemaining,
      qadaCompletedTotal: qadaCompletedTotal ?? this.qadaCompletedTotal,
      lastUndo: clearUndo ? null : (lastUndo ?? this.lastUndo),
    );
  }

  @override
  List<Object?> get props => [
    fastedDays,
    qadaRemaining,
    qadaCompletedTotal,
    lastUndo,
  ];
}

/// Manages Daily Fasting, Sunnah Fasting (Hijri-aware), and Qada Fasting Days.
class FastingService {
  static const String _prefKey = 'fasting_tracker_v1';

  static const String iftarDuaa =
      'ذَهَبَ الظَّمَأُ، وَابْتَلَّتِ الْعُرُوقُ، وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ';

  static const List<String> _hijriMonths = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  final ValueNotifier<FastingState> state = ValueNotifier<FastingState>(
    const FastingState(),
  );

  static String dateKeyOf(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  static String typeLabel(FastingType type) => switch (type) {
    FastingType.qada => 'صيام قضاء',
    FastingType.sunnah => 'صيام سُنّة',
    FastingType.ramadan => 'صيام رمضان',
    FastingType.voluntary => 'صيام تطوع',
  };

  static String hijriDateLabel(DateTime date) {
    final h = HijriCalendar.fromDate(date);
    final monthName = _hijriMonths[(h.hMonth - 1).clamp(0, 11)];
    return '${h.hDay} $monthName ${h.hYear} هـ';
  }

  /// Eid al-Fitr (1 Shawwal), Eid al-Adha (10 Dhul-Hijjah), and Tashreeq (11–13 Dhul-Hijjah).
  static bool isForbiddenFastingDay(DateTime date) {
    final h = HijriCalendar.fromDate(date);
    if (h.hMonth == 10 && h.hDay == 1) return true;
    if (h.hMonth == 12 && h.hDay >= 10 && h.hDay <= 13) return true;
    return false;
  }

  /// Returns the Islamic Sunnah/obligatory fasting occasion for [date], if any.
  static String? occasionForDate(DateTime date) {
    if (isForbiddenFastingDay(date)) return null;
    final h = HijriCalendar.fromDate(date);

    if (h.hMonth == 9) return 'شهر رمضان المبارك';
    if (h.hMonth == 12 && h.hDay == 9) return 'يوم عرفة — يُكفّر سنتين';
    if (h.hMonth == 1 && h.hDay == 10) return 'يوم عاشوراء — يُكفّر سنة ماضية';
    if (h.hMonth == 1 && h.hDay == 9) return 'يوم تاسوعاء';
    if (h.hMonth == 12 && h.hDay >= 1 && h.hDay <= 8) {
      return 'العشر الأوائل من ذي الحجة';
    }

    final tags = <String>[];
    if (h.hDay >= 13 && h.hDay <= 15) {
      tags.add('الأيام البيض (${h.hDay} هـ)');
    }
    if (date.weekday == DateTime.monday) {
      tags.add('سُنّة الإثنين');
    } else if (date.weekday == DateTime.thursday) {
      tags.add('سُنّة الخميس');
    }
    if (h.hMonth == 10 && h.hDay >= 2 && tags.isEmpty) {
      tags.add('الست من شوال');
    }

    if (tags.isEmpty) return null;
    return tags.join(' • ');
  }

  /// Scans ahead from [from] and returns the next [count] Sunnah fasting days.
  static List<UpcomingSunnahDay> upcomingSunnahDays(
    DateTime from, {
    int count = 5,
  }) {
    final results = <UpcomingSunnahDay>[];
    final start = DateTime(from.year, from.month, from.day);

    for (var offset = 0; offset < 45 && results.length < count; offset++) {
      final candidate = start.add(Duration(days: offset));
      if (isForbiddenFastingDay(candidate)) continue;
      final h = HijriCalendar.fromDate(candidate);
      if (h.hMonth == 9) continue; // Skip Ramadan when listing Sunnah days

      final isWhite = h.hDay >= 13 && h.hDay <= 15;
      final isMonThu =
          candidate.weekday == DateTime.monday ||
          candidate.weekday == DateTime.thursday;
      final isSpecial =
          (h.hMonth == 12 && h.hDay == 9) ||
          (h.hMonth == 1 && (h.hDay == 9 || h.hDay == 10));

      if (isWhite || isMonThu || isSpecial) {
        final occasion = occasionForDate(candidate);
        if (occasion != null) {
          results.add(
            UpcomingSunnahDay(
              date: candidate,
              hijriLabel: hijriDateLabel(candidate),
              occasion: occasion,
              isWhiteDay: isWhite,
            ),
          );
        }
      }
    }
    return results;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final daysMap = <String, FastingType>{};
        final rawDays = decoded['fastedDays'];
        if (rawDays is Map) {
          for (final entry in rawDays.entries) {
            final typeName = entry.value?.toString() ?? '';
            final match = FastingType.values.where((t) => t.name == typeName);
            if (match.isNotEmpty) {
              daysMap[entry.key.toString()] = match.first;
            }
          }
        }
        final rem = ((decoded['qadaRemaining'] as num?)?.toInt() ?? 0).clamp(
          0,
          9999,
        );
        final done = ((decoded['qadaCompletedTotal'] as num?)?.toInt() ?? 0)
            .clamp(0, 99999);
        state.value = FastingState(
          fastedDays: daysMap,
          qadaRemaining: rem,
          qadaCompletedTotal: done,
        );
      }
    } catch (_) {
      state.value = const FastingState();
    }
  }

  Future<void> toggleFastingForDate({
    required DateTime date,
    required FastingType type,
  }) async {
    final current = state.value;
    final key = dateKeyOf(date);
    final nextMap = Map<String, FastingType>.from(current.fastedDays);
    var nextRem = current.qadaRemaining;
    var nextDone = current.qadaCompletedTotal;

    final existing = nextMap[key];
    String desc;
    if (existing != null) {
      nextMap.remove(key);
      if (existing == FastingType.qada) {
        nextRem++;
        if (nextDone > 0) nextDone--;
      }
      desc = 'إلغاء تسجيل صيام يوم $key';
    } else {
      nextMap[key] = type;
      if (type == FastingType.qada) {
        if (nextRem > 0) nextRem--;
        nextDone++;
      }
      desc = 'تسجيل ${typeLabel(type)}';
    }

    final snapshot = FastingUndoSnapshot(
      fastedDays: Map<String, FastingType>.from(current.fastedDays),
      qadaRemaining: current.qadaRemaining,
      qadaCompletedTotal: current.qadaCompletedTotal,
      description: desc,
    );

    state.value = current.copyWith(
      fastedDays: nextMap,
      qadaRemaining: nextRem,
      qadaCompletedTotal: nextDone,
      lastUndo: snapshot,
    );
    await _persist();
  }

  Future<void> setQadaDays(int days) async {
    final current = state.value;
    final clamped = days.clamp(0, 9999);
    final snapshot = FastingUndoSnapshot(
      fastedDays: Map<String, FastingType>.from(current.fastedDays),
      qadaRemaining: current.qadaRemaining,
      qadaCompletedTotal: current.qadaCompletedTotal,
      description: 'تعديل أيام قضاء الصيام',
    );
    state.value = current.copyWith(qadaRemaining: clamped, lastUndo: snapshot);
    await _persist();
  }

  Future<bool> markOneQadaDayDone() async {
    final current = state.value;
    if (current.qadaRemaining <= 0) return false;

    final todayKey = dateKeyOf(DateTime.now());
    final nextMap = Map<String, FastingType>.from(current.fastedDays);
    // Also tag today as Qada if today isn't already logged.
    nextMap.putIfAbsent(todayKey, () => FastingType.qada);

    final snapshot = FastingUndoSnapshot(
      fastedDays: Map<String, FastingType>.from(current.fastedDays),
      qadaRemaining: current.qadaRemaining,
      qadaCompletedTotal: current.qadaCompletedTotal,
      description: 'قضاء يوم صيام',
    );

    state.value = current.copyWith(
      fastedDays: nextMap,
      qadaRemaining: current.qadaRemaining - 1,
      qadaCompletedTotal: current.qadaCompletedTotal + 1,
      lastUndo: snapshot,
    );
    await _persist();
    return true;
  }

  Future<bool> undoLastAction() async {
    final current = state.value;
    final snap = current.lastUndo;
    if (snap == null) return false;

    state.value = current.copyWith(
      fastedDays: Map<String, FastingType>.from(snap.fastedDays),
      qadaRemaining: snap.qadaRemaining,
      qadaCompletedTotal: snap.qadaCompletedTotal,
      clearUndo: true,
    );
    await _persist();
    return true;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final s = state.value;
    await prefs.setString(
      _prefKey,
      jsonEncode({
        'fastedDays': {
          for (final entry in s.fastedDays.entries) entry.key: entry.value.name,
        },
        'qadaRemaining': s.qadaRemaining,
        'qadaCompletedTotal': s.qadaCompletedTotal,
      }),
    );
  }
}
