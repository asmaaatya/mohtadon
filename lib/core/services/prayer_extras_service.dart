import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Metadata for a single voluntary (Sunnah/Nafl) prayer item.
class NaflPrayerDefinition {
  const NaflPrayerDefinition({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.rakaat,
    required this.isRawatib,
    required this.virtue,
  });

  final String key;
  final String title;
  final String subtitle;
  final int rakaat;
  final bool isRawatib;
  final String virtue;
}

/// Snapshot used to support one-tap Undo on Qada updates.
class QadaUndoSnapshot {
  const QadaUndoSnapshot({
    required this.remaining,
    required this.completedTotal,
    required this.completedToday,
    required this.description,
  });

  final Map<String, int> remaining;
  final int completedTotal;
  final int completedToday;
  final String description;
}

class PrayerExtrasState extends Equatable {
  const PrayerExtrasState({
    this.nawafilByDate = const {},
    this.qiyamRakaatByDate = const {},
    this.witrRakaatByDate = const {},
    this.qadaRemaining = const {
      'fajr': 0,
      'dhuhr': 0,
      'asr': 0,
      'maghrib': 0,
      'isha': 0,
    },
    this.qadaCompletedTotal = 0,
    this.qadaCompletedToday = 0,
    this.qadaTodayKey = '',
    this.qadaDailyGoal = 5,
    this.lastUndo,
  });

  /// Map of dateKey (`yyyy-MM-dd`) -> set of completed Nafl keys.
  final Map<String, Set<String>> nawafilByDate;

  /// Optional rakaat count for Qiyam Al-Layl per date.
  final Map<String, int> qiyamRakaatByDate;

  /// Optional rakaat count for Witr (1 or 3) per date.
  final Map<String, int> witrRakaatByDate;

  /// Remaining missed prayers by prayer key.
  final Map<String, int> qadaRemaining;
  final int qadaCompletedTotal;
  final int qadaCompletedToday;
  final String qadaTodayKey;
  final int qadaDailyGoal;
  final QadaUndoSnapshot? lastUndo;

  static const List<String> prayerKeys = [
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  static String prayerArabicName(String key) => switch (key) {
    'fajr' => 'الفجر',
    'dhuhr' => 'الظهر',
    'asr' => 'العصر',
    'maghrib' => 'المغرب',
    'isha' => 'العشاء',
    _ => key,
  };

  int get totalQadaRemaining =>
      qadaRemaining.values.fold<int>(0, (sum, v) => sum + v);

  int get totalQadaPlanned => totalQadaRemaining + qadaCompletedTotal;

  double get qadaProgress {
    final total = totalQadaPlanned;
    if (total <= 0) return 0;
    return (qadaCompletedTotal / total).clamp(0.0, 1.0);
  }

  int get estimatedQadaDaysRemaining {
    final rem = totalQadaRemaining;
    if (rem <= 0) return 0;
    final goal = qadaDailyGoal < 1 ? 1 : qadaDailyGoal;
    return (rem / goal).ceil();
  }

  DateTime? get estimatedQadaFinishDate {
    final days = estimatedQadaDaysRemaining;
    if (days <= 0) return null;
    return DateTime.now().add(Duration(days: days));
  }

  bool isNaflDone(String dateKey, String naflKey) =>
      nawafilByDate[dateKey]?.contains(naflKey) ?? false;

  int rawatibRakaatForDate(String dateKey) {
    final doneSet = nawafilByDate[dateKey] ?? const <String>{};
    var sum = 0;
    for (final def in PrayerExtrasService.rawatibDefinitions) {
      if (doneSet.contains(def.key)) {
        sum += def.rakaat;
      }
    }
    return sum;
  }

  int completedNawafilCount(String dateKey) =>
      nawafilByDate[dateKey]?.length ?? 0;

  int qiyamRakaatForDate(String dateKey) => qiyamRakaatByDate[dateKey] ?? 2;

  int witrRakaatForDate(String dateKey) => witrRakaatByDate[dateKey] ?? 3;

  PrayerExtrasState copyWith({
    Map<String, Set<String>>? nawafilByDate,
    Map<String, int>? qiyamRakaatByDate,
    Map<String, int>? witrRakaatByDate,
    Map<String, int>? qadaRemaining,
    int? qadaCompletedTotal,
    int? qadaCompletedToday,
    String? qadaTodayKey,
    int? qadaDailyGoal,
    QadaUndoSnapshot? lastUndo,
    bool clearUndo = false,
  }) {
    return PrayerExtrasState(
      nawafilByDate: nawafilByDate ?? this.nawafilByDate,
      qiyamRakaatByDate: qiyamRakaatByDate ?? this.qiyamRakaatByDate,
      witrRakaatByDate: witrRakaatByDate ?? this.witrRakaatByDate,
      qadaRemaining: qadaRemaining ?? this.qadaRemaining,
      qadaCompletedTotal: qadaCompletedTotal ?? this.qadaCompletedTotal,
      qadaCompletedToday: qadaCompletedToday ?? this.qadaCompletedToday,
      qadaTodayKey: qadaTodayKey ?? this.qadaTodayKey,
      qadaDailyGoal: qadaDailyGoal ?? this.qadaDailyGoal,
      lastUndo: clearUndo ? null : (lastUndo ?? this.lastUndo),
    );
  }

  @override
  List<Object?> get props => [
    nawafilByDate,
    qiyamRakaatByDate,
    witrRakaatByDate,
    qadaRemaining,
    qadaCompletedTotal,
    qadaCompletedToday,
    qadaTodayKey,
    qadaDailyGoal,
    lastUndo,
  ];
}

/// Manages Voluntary Prayers (السنن الرواتب والنوافل) and Missed Prayers Makeup
/// (قضاء الفوائت) with local persistence via SharedPreferences.
class PrayerExtrasService {
  static const String _prefNawafilKey = 'prayer_extras_nawafil_v1';
  static const String _prefQiyamRakaatKey = 'prayer_extras_qiyam_rakaat_v1';
  static const String _prefWitrRakaatKey = 'prayer_extras_witr_rakaat_v1';
  static const String _prefQadaKey = 'prayer_extras_qada_v1';

  static const List<NaflPrayerDefinition> rawatibDefinitions = [
    NaflPrayerDefinition(
      key: 'rawatib_fajr_before',
      title: 'سُنّة الفجر القبلية',
      subtitle: 'ركعتان قبل الفجر',
      rakaat: 2,
      isRawatib: true,
      virtue: 'ركعتا الفجر خير من الدنيا وما فيها.',
    ),
    NaflPrayerDefinition(
      key: 'rawatib_dhuhr_before',
      title: 'سُنّة الظهر القبلية',
      subtitle: 'أربع ركعات قبل الظهر (مثنى مثنى)',
      rakaat: 4,
      isRawatib: true,
      virtue: 'من السنن الرواتب المؤكدة (12 ركعة).',
    ),
    NaflPrayerDefinition(
      key: 'rawatib_dhuhr_after',
      title: 'سُنّة الظهر البعدية',
      subtitle: 'ركعتان بعد الظهر',
      rakaat: 2,
      isRawatib: true,
      virtue: 'من حافظ على أربع قبل الظهر وأربع بعدها حرّمه الله على النار.',
    ),
    NaflPrayerDefinition(
      key: 'rawatib_maghrib_after',
      title: 'سُنّة المغرب البعدية',
      subtitle: 'ركعتان بعد المغرب',
      rakaat: 2,
      isRawatib: true,
      virtue: 'تُكمل بها السنن الرواتب اليومية.',
    ),
    NaflPrayerDefinition(
      key: 'rawatib_isha_after',
      title: 'سُنّة العشاء البعدية',
      subtitle: 'ركعتان بعد العشاء',
      rakaat: 2,
      isRawatib: true,
      virtue: 'ختام السنن الرواتب الاثنتي عشرة لبناء بيت في الجنة.',
    ),
  ];

  static const List<NaflPrayerDefinition> voluntaryDefinitions = [
    NaflPrayerDefinition(
      key: 'duha',
      title: 'صلاة الضحى',
      subtitle: 'من بعد الشروق بـ 15 دقيقة حتى قبل الظهر',
      rakaat: 2,
      isRawatib: false,
      virtue: 'تُجزئ عن صدقة 360 مفصلاً في جسد الإنسان.',
    ),
    NaflPrayerDefinition(
      key: 'qiyam',
      title: 'قيام الليل / التهجد',
      subtitle: 'بعد صلاة العشاء وحتى الفجر',
      rakaat: 2,
      isRawatib: false,
      virtue: 'أفضل الصلاة بعد الفريضة صلاة الليل.',
    ),
    NaflPrayerDefinition(
      key: 'witr',
      title: 'صلاة الوتر',
      subtitle: 'ختام صلاة الليل (ركعة أو ثلاث)',
      rakaat: 3,
      isRawatib: false,
      virtue: 'إن الله وتر يحب الوتر فأوتروا يا أهل القرآن.',
    ),
  ];

  final ValueNotifier<PrayerExtrasState> state =
      ValueNotifier<PrayerExtrasState>(const PrayerExtrasState());

  static String dateKeyOf(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = dateKeyOf(DateTime.now());

    final nawafilMap = <String, Set<String>>{};
    final rawNawafil = prefs.getString(_prefNawafilKey);
    if (rawNawafil != null && rawNawafil.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawNawafil);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            if (entry.value is List) {
              nawafilMap[entry.key] = (entry.value as List)
                  .map((e) => e.toString())
                  .toSet();
            }
          }
        }
      } catch (_) {}
    }

    final qiyamMap = _readIntMap(prefs.getString(_prefQiyamRakaatKey));
    final witrMap = _readIntMap(prefs.getString(_prefWitrRakaatKey));

    var remaining = <String, int>{
      for (final k in PrayerExtrasState.prayerKeys) k: 0,
    };
    var completedTotal = 0;
    var completedToday = 0;
    var savedTodayKey = todayKey;
    var dailyGoal = 5;

    final rawQada = prefs.getString(_prefQadaKey);
    if (rawQada != null && rawQada.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawQada);
        if (decoded is Map<String, dynamic>) {
          final remRaw = decoded['remaining'];
          if (remRaw is Map) {
            for (final k in PrayerExtrasState.prayerKeys) {
              final v = (remRaw[k] as num?)?.toInt() ?? 0;
              remaining[k] = v < 0 ? 0 : v;
            }
          }
          completedTotal = (decoded['completedTotal'] as num?)?.toInt() ?? 0;
          savedTodayKey = (decoded['todayKey'] ?? todayKey).toString();
          completedToday = savedTodayKey == todayKey
              ? ((decoded['completedToday'] as num?)?.toInt() ?? 0)
              : 0;
          dailyGoal = ((decoded['dailyGoal'] as num?)?.toInt() ?? 5).clamp(
            1,
            25,
          );
        }
      } catch (_) {}
    }

    state.value = PrayerExtrasState(
      nawafilByDate: nawafilMap,
      qiyamRakaatByDate: qiyamMap,
      witrRakaatByDate: witrMap,
      qadaRemaining: remaining,
      qadaCompletedTotal: completedTotal,
      qadaCompletedToday: completedToday,
      qadaTodayKey: todayKey,
      qadaDailyGoal: dailyGoal,
    );
  }

  Map<String, int> _readIntMap(String? raw) {
    final map = <String, int>{};
    if (raw == null || raw.isEmpty) return map;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        for (final entry in decoded.entries) {
          final v = (entry.value as num?)?.toInt();
          if (v != null) map[entry.key] = v;
        }
      }
    } catch (_) {}
    return map;
  }

  Future<void> toggleNafl({
    required DateTime date,
    required String naflKey,
  }) async {
    final key = dateKeyOf(date);
    final updated = Map<String, Set<String>>.from(state.value.nawafilByDate);
    final daySet = Set<String>.from(updated[key] ?? const <String>{});
    if (daySet.contains(naflKey)) {
      daySet.remove(naflKey);
    } else {
      daySet.add(naflKey);
    }
    updated[key] = daySet;
    state.value = state.value.copyWith(nawafilByDate: updated);
    await _persistNawafil();
  }

  Future<void> setQiyamRakaat({
    required DateTime date,
    required int rakaat,
  }) async {
    final key = dateKeyOf(date);
    final clamped = rakaat.clamp(2, 20);
    final updated = Map<String, int>.from(state.value.qiyamRakaatByDate);
    updated[key] = clamped;
    state.value = state.value.copyWith(qiyamRakaatByDate: updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefQiyamRakaatKey, jsonEncode(updated));
  }

  Future<void> setWitrRakaat({
    required DateTime date,
    required int rakaat,
  }) async {
    final key = dateKeyOf(date);
    final valid = rakaat == 1 ? 1 : 3;
    final updated = Map<String, int>.from(state.value.witrRakaatByDate);
    updated[key] = valid;
    state.value = state.value.copyWith(witrRakaatByDate: updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefWitrRakaatKey, jsonEncode(updated));
  }

  /// Quick calculator: adds [days] missed days across all 5 daily prayers.
  Future<void> addMissedDays(int days) async {
    if (days <= 0) return;
    final current = state.value;
    final snapshot = QadaUndoSnapshot(
      remaining: Map<String, int>.from(current.qadaRemaining),
      completedTotal: current.qadaCompletedTotal,
      completedToday: current.qadaCompletedToday,
      description: 'إضافة $days يوم إلى الفوائت',
    );
    final nextRemaining = Map<String, int>.from(current.qadaRemaining);
    for (final k in PrayerExtrasState.prayerKeys) {
      nextRemaining[k] = (nextRemaining[k] ?? 0) + days;
    }
    state.value = current.copyWith(
      qadaRemaining: nextRemaining,
      lastUndo: snapshot,
    );
    await _persistQada();
  }

  /// Adds a single missed prayer (e.g. from a past unprayed day in Fard tab).
  Future<void> addSingleMissedPrayer(String prayerKey) async {
    if (!PrayerExtrasState.prayerKeys.contains(prayerKey)) return;
    final current = state.value;
    final snapshot = QadaUndoSnapshot(
      remaining: Map<String, int>.from(current.qadaRemaining),
      completedTotal: current.qadaCompletedTotal,
      completedToday: current.qadaCompletedToday,
      description:
          'إضافة صلاة ${PrayerExtrasState.prayerArabicName(prayerKey)} للفوائت',
    );
    final nextRemaining = Map<String, int>.from(current.qadaRemaining);
    nextRemaining[prayerKey] = (nextRemaining[prayerKey] ?? 0) + 1;
    state.value = current.copyWith(
      qadaRemaining: nextRemaining,
      lastUndo: snapshot,
    );
    await _persistQada();
  }

  /// Sets exact remaining missed counts for each of the 5 prayers.
  Future<void> setMissedCounts(Map<String, int> counts) async {
    final current = state.value;
    final snapshot = QadaUndoSnapshot(
      remaining: Map<String, int>.from(current.qadaRemaining),
      completedTotal: current.qadaCompletedTotal,
      completedToday: current.qadaCompletedToday,
      description: 'تعديل عدد الفوائت',
    );
    final nextRemaining = <String, int>{
      for (final k in PrayerExtrasState.prayerKeys)
        k: (counts[k] ?? current.qadaRemaining[k] ?? 0).clamp(0, 99999),
    };
    state.value = current.copyWith(
      qadaRemaining: nextRemaining,
      lastUndo: snapshot,
    );
    await _persistQada();
  }

  /// Marks 1 missed prayer of [prayerKey] as made up (قضيتها).
  Future<bool> markQadaPrayed(String prayerKey) async {
    final current = state.value;
    final rem = current.qadaRemaining[prayerKey] ?? 0;
    if (rem <= 0) return false;

    final todayKey = dateKeyOf(DateTime.now());
    final todayBase = current.qadaTodayKey == todayKey
        ? current.qadaCompletedToday
        : 0;

    final snapshot = QadaUndoSnapshot(
      remaining: Map<String, int>.from(current.qadaRemaining),
      completedTotal: current.qadaCompletedTotal,
      completedToday: todayBase,
      description: 'قضاء صلاة ${PrayerExtrasState.prayerArabicName(prayerKey)}',
    );

    final nextRemaining = Map<String, int>.from(current.qadaRemaining);
    nextRemaining[prayerKey] = rem - 1;

    state.value = current.copyWith(
      qadaRemaining: nextRemaining,
      qadaCompletedTotal: current.qadaCompletedTotal + 1,
      qadaCompletedToday: todayBase + 1,
      qadaTodayKey: todayKey,
      lastUndo: snapshot,
    );
    await _persistQada();
    return true;
  }

  /// Makes up 1 prayer from each of the 5 prayers that still has remaining > 0.
  Future<int> markFullDayQada() async {
    final current = state.value;
    final todayKey = dateKeyOf(DateTime.now());
    final todayBase = current.qadaTodayKey == todayKey
        ? current.qadaCompletedToday
        : 0;

    final nextRemaining = Map<String, int>.from(current.qadaRemaining);
    var decremented = 0;
    for (final k in PrayerExtrasState.prayerKeys) {
      final rem = nextRemaining[k] ?? 0;
      if (rem > 0) {
        nextRemaining[k] = rem - 1;
        decremented++;
      }
    }
    if (decremented == 0) return 0;

    final snapshot = QadaUndoSnapshot(
      remaining: Map<String, int>.from(current.qadaRemaining),
      completedTotal: current.qadaCompletedTotal,
      completedToday: todayBase,
      description: 'قضاء يوم كامل ($decremented صلوات)',
    );

    state.value = current.copyWith(
      qadaRemaining: nextRemaining,
      qadaCompletedTotal: current.qadaCompletedTotal + decremented,
      qadaCompletedToday: todayBase + decremented,
      qadaTodayKey: todayKey,
      lastUndo: snapshot,
    );
    await _persistQada();
    return decremented;
  }

  Future<bool> undoLastQadaAction() async {
    final current = state.value;
    final snap = current.lastUndo;
    if (snap == null) return false;

    state.value = current.copyWith(
      qadaRemaining: Map<String, int>.from(snap.remaining),
      qadaCompletedTotal: snap.completedTotal,
      qadaCompletedToday: snap.completedToday,
      clearUndo: true,
    );
    await _persistQada();
    return true;
  }

  Future<void> setQadaDailyGoal(int prayersPerDay) async {
    final clamped = prayersPerDay.clamp(1, 25);
    state.value = state.value.copyWith(qadaDailyGoal: clamped);
    await _persistQada();
  }

  Future<void> resetQada() async {
    final todayKey = dateKeyOf(DateTime.now());
    state.value = state.value.copyWith(
      qadaRemaining: {for (final k in PrayerExtrasState.prayerKeys) k: 0},
      qadaCompletedTotal: 0,
      qadaCompletedToday: 0,
      qadaTodayKey: todayKey,
      clearUndo: true,
    );
    await _persistQada();
  }

  Future<void> _persistNawafil() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = <String, List<String>>{
      for (final entry in state.value.nawafilByDate.entries)
        entry.key: entry.value.toList(),
    };
    await prefs.setString(_prefNawafilKey, jsonEncode(encoded));
  }

  Future<void> _persistQada() async {
    final prefs = await SharedPreferences.getInstance();
    final s = state.value;
    await prefs.setString(
      _prefQadaKey,
      jsonEncode({
        'remaining': s.qadaRemaining,
        'completedTotal': s.qadaCompletedTotal,
        'completedToday': s.qadaCompletedToday,
        'todayKey': s.qadaTodayKey,
        'dailyGoal': s.qadaDailyGoal,
      }),
    );
  }
}
