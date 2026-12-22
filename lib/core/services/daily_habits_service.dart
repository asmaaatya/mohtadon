import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mohtadon/core/services/azan_notification_service.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';
import 'package:mohtadon/features/azkar/data/services/azkar_audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AzkarSlot { morning, evening, sleep }

enum TapFeedbackMode { haptic, sound, both, silent }

class DailyHabitsState extends Equatable {
  const DailyHabitsState({
    this.dateKey = '',
    this.morningDone = false,
    this.eveningDone = false,
    this.sleepDone = false,
    this.morningProgress = 0.0,
    this.eveningProgress = 0.0,
    this.sleepProgress = 0.0,
    this.fridayKahfDone = false,
    this.fridaySalawatCount = 0,
    this.todayPrayersDone = 0,
    this.todayPerformedPrayers = const {},
    this.yesterdayIshaPerformed = false,
    this.feedbackMode = TapFeedbackMode.haptic,
    this.azkarRemindersEnabled = true,
  });

  final String dateKey;
  final bool morningDone;
  final bool eveningDone;
  final bool sleepDone;
  final double morningProgress;
  final double eveningProgress;
  final double sleepProgress;
  final bool fridayKahfDone;
  final int fridaySalawatCount;
  final int todayPrayersDone;
  final Set<String> todayPerformedPrayers;
  final bool yesterdayIshaPerformed;
  final TapFeedbackMode feedbackMode;
  final bool azkarRemindersEnabled;

  int get completedAzkarSlotsCount =>
      (morningDone ? 1 : 0) + (eveningDone ? 1 : 0) + (sleepDone ? 1 : 0);

  bool isSlotDone(AzkarSlot slot) {
    return switch (slot) {
      AzkarSlot.morning => morningDone,
      AzkarSlot.evening => eveningDone,
      AzkarSlot.sleep => sleepDone,
    };
  }

  double slotProgress(AzkarSlot slot) {
    return switch (slot) {
      AzkarSlot.morning => morningProgress,
      AzkarSlot.evening => eveningProgress,
      AzkarSlot.sleep => sleepProgress,
    };
  }

  DailyHabitsState copyWith({
    String? dateKey,
    bool? morningDone,
    bool? eveningDone,
    bool? sleepDone,
    double? morningProgress,
    double? eveningProgress,
    double? sleepProgress,
    bool? fridayKahfDone,
    int? fridaySalawatCount,
    int? todayPrayersDone,
    Set<String>? todayPerformedPrayers,
    bool? yesterdayIshaPerformed,
    TapFeedbackMode? feedbackMode,
    bool? azkarRemindersEnabled,
  }) {
    return DailyHabitsState(
      dateKey: dateKey ?? this.dateKey,
      morningDone: morningDone ?? this.morningDone,
      eveningDone: eveningDone ?? this.eveningDone,
      sleepDone: sleepDone ?? this.sleepDone,
      morningProgress: morningProgress ?? this.morningProgress,
      eveningProgress: eveningProgress ?? this.eveningProgress,
      sleepProgress: sleepProgress ?? this.sleepProgress,
      fridayKahfDone: fridayKahfDone ?? this.fridayKahfDone,
      fridaySalawatCount: fridaySalawatCount ?? this.fridaySalawatCount,
      todayPrayersDone: todayPrayersDone ?? this.todayPrayersDone,
      todayPerformedPrayers:
          todayPerformedPrayers ?? this.todayPerformedPrayers,
      yesterdayIshaPerformed:
          yesterdayIshaPerformed ?? this.yesterdayIshaPerformed,
      feedbackMode: feedbackMode ?? this.feedbackMode,
      azkarRemindersEnabled:
          azkarRemindersEnabled ?? this.azkarRemindersEnabled,
    );
  }

  @override
  List<Object?> get props => [
    dateKey,
    morningDone,
    eveningDone,
    sleepDone,
    morningProgress,
    eveningProgress,
    sleepProgress,
    fridayKahfDone,
    fridaySalawatCount,
    todayPrayersDone,
    todayPerformedPrayers,
    yesterdayIshaPerformed,
    feedbackMode,
    azkarRemindersEnabled,
  ];
}

class DailyHabitsService {
  static const String _prefFeedbackMode = 'tap_feedback_mode_v1';
  static const String _prefAzkarReminders = 'azkar_reminders_enabled_v1';

  final ValueNotifier<DailyHabitsState> state = ValueNotifier(
    const DailyHabitsState(),
  );

  List<AzkarCategoryModel>? _cachedAzkar;

  static String todayKey([DateTime? now]) =>
      DateFormat('yyyy-MM-dd').format(now ?? DateTime.now());

  /// Resolves the active contextual Azkar slot for the given wall-clock time.
  static AzkarSlot currentSlot([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final minutes = dt.hour * 60 + dt.minute;
    // 03:30 - 14:59 -> Morning, 15:00 - 20:59 -> Evening, 21:00 - 03:29 -> Sleep
    if (minutes >= 210 && minutes < 900) {
      return AzkarSlot.morning;
    } else if (minutes >= 900 && minutes < 1260) {
      return AzkarSlot.evening;
    }
    return AzkarSlot.sleep;
  }

  static String slotTitle(AzkarSlot slot) {
    return switch (slot) {
      AzkarSlot.morning => 'أذكار الصباح',
      AzkarSlot.evening => 'أذكار المساء',
      AzkarSlot.sleep => 'أذكار النوم',
    };
  }

  static String slotSubtitle(AzkarSlot slot) {
    return switch (slot) {
      AzkarSlot.morning => 'ابدأ يومك بحصن المسلم وذكر الله',
      AzkarSlot.evening => 'حصّن مساءك بأذكار المساء المباركة',
      AzkarSlot.sleep => 'اختم يومك بسكينة وطمأنينة قبل النوم',
    };
  }

  static String feedbackModeLabel(TapFeedbackMode mode) {
    return switch (mode) {
      TapFeedbackMode.haptic => 'اهتزاز فقط',
      TapFeedbackMode.sound => 'صوت خفيف',
      TapFeedbackMode.both => 'صوت واهتزاز',
      TapFeedbackMode.silent => 'صامت',
    };
  }

  Future<void> init() async {
    await refreshForToday();
  }

  Future<void> refreshForToday() async {
    final prefs = await SharedPreferences.getInstance();
    final key = todayKey();

    final modeIndex = prefs.getInt(_prefFeedbackMode) ?? 0;
    final mode = TapFeedbackMode
        .values[modeIndex.clamp(0, TapFeedbackMode.values.length - 1)];
    final remindersEnabled = prefs.getBool(_prefAzkarReminders) ?? true;

    final performedSet = _performedPrayersSet(prefs, key);
    final yesterdayKey = todayKey(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    final yesterdayIsha = prefs.getBool('prayer_${yesterdayKey}_isha') ?? false;

    state.value = DailyHabitsState(
      dateKey: key,
      morningDone: prefs.getBool('azkar_${key}_morning_done') ?? false,
      eveningDone: prefs.getBool('azkar_${key}_evening_done') ?? false,
      sleepDone: prefs.getBool('azkar_${key}_sleep_done') ?? false,
      morningProgress: prefs.getDouble('azkar_${key}_morning_prog') ?? 0.0,
      eveningProgress: prefs.getDouble('azkar_${key}_evening_prog') ?? 0.0,
      sleepProgress: prefs.getDouble('azkar_${key}_sleep_prog') ?? 0.0,
      fridayKahfDone: prefs.getBool('friday_${key}_kahf_done') ?? false,
      fridaySalawatCount: prefs.getInt('friday_${key}_salawat') ?? 0,
      todayPrayersDone: performedSet.length,
      todayPerformedPrayers: performedSet,
      yesterdayIshaPerformed: yesterdayIsha,
      feedbackMode: mode,
      azkarRemindersEnabled: remindersEnabled,
    );

    if (remindersEnabled) {
      await _syncAzkarReminders();
    }
  }

  Future<void> refreshTodayPrayersCount() async {
    final prefs = await SharedPreferences.getInstance();
    final key = todayKey();
    final performedSet = _performedPrayersSet(prefs, key);
    final yesterdayKey = todayKey(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    final yesterdayIsha = prefs.getBool('prayer_${yesterdayKey}_isha') ?? false;
    state.value = state.value.copyWith(
      dateKey: key,
      todayPrayersDone: performedSet.length,
      todayPerformedPrayers: performedSet,
      yesterdayIshaPerformed: yesterdayIsha,
    );
  }

  Set<String> _performedPrayersSet(SharedPreferences prefs, String key) {
    const keys = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
    final performed = <String>{};
    for (final k in keys) {
      if (prefs.getBool('prayer_${key}_$k') ?? false) {
        performed.add(k);
      }
    }
    return performed;
  }

  Future<void> updateAzkarSlotProgress({
    required AzkarSlot slot,
    required double progress,
    required bool isDone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = todayKey();
    final slotKey = slot.name;
    final clamped = progress.clamp(0.0, 1.0);

    await prefs.setDouble('azkar_${key}_${slotKey}_prog', clamped);
    await prefs.setBool('azkar_${key}_${slotKey}_done', isDone);

    final current = state.value;
    state.value = switch (slot) {
      AzkarSlot.morning => current.copyWith(
        dateKey: key,
        morningProgress: clamped,
        morningDone: isDone,
      ),
      AzkarSlot.evening => current.copyWith(
        dateKey: key,
        eveningProgress: clamped,
        eveningDone: isDone,
      ),
      AzkarSlot.sleep => current.copyWith(
        dateKey: key,
        sleepProgress: clamped,
        sleepDone: isDone,
      ),
    };

    // Contextually silence today's reminder once the user finishes that slot
    if (isDone) {
      await AzanNotificationService.cancelAzkarSlotReminder(slot);
    }
  }

  Future<void> markFridayKahfDone({bool done = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final key = todayKey();
    await prefs.setBool('friday_${key}_kahf_done', done);
    state.value = state.value.copyWith(dateKey: key, fridayKahfDone: done);
  }

  Future<void> incrementFridaySalawat() async {
    await playTapFeedback();
    final prefs = await SharedPreferences.getInstance();
    final key = todayKey();
    final nextCount = state.value.fridaySalawatCount + 1;
    await prefs.setInt('friday_${key}_salawat', nextCount);
    state.value = state.value.copyWith(
      dateKey: key,
      fridaySalawatCount: nextCount,
    );
  }

  Future<void> cycleFeedbackMode() async {
    final modes = TapFeedbackMode.values;
    final nextIndex = (state.value.feedbackMode.index + 1) % modes.length;
    await setFeedbackMode(modes[nextIndex]);
  }

  Future<void> setFeedbackMode(TapFeedbackMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefFeedbackMode, mode.index);
    state.value = state.value.copyWith(feedbackMode: mode);
    await playTapFeedback();
  }

  Future<void> playTapFeedback() async {
    switch (state.value.feedbackMode) {
      case TapFeedbackMode.haptic:
        await HapticFeedback.lightImpact();
      case TapFeedbackMode.sound:
        await SystemSound.play(SystemSoundType.click);
      case TapFeedbackMode.both:
        await HapticFeedback.lightImpact();
        await SystemSound.play(SystemSoundType.click);
      case TapFeedbackMode.silent:
        break;
    }
  }

  Future<void> setAzkarRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefAzkarReminders, enabled);
    state.value = state.value.copyWith(azkarRemindersEnabled: enabled);
    if (enabled) {
      await _syncAzkarReminders();
    } else {
      await AzanNotificationService.cancelAllAzkarReminders();
    }
  }

  Future<void> _syncAzkarReminders() async {
    final current = state.value;
    if (!current.morningDone) {
      await AzanNotificationService.scheduleAzkarSlotReminder(
        slot: AzkarSlot.morning,
        hour: 7,
        minute: 0,
      );
    }
    if (!current.eveningDone) {
      await AzanNotificationService.scheduleAzkarSlotReminder(
        slot: AzkarSlot.evening,
        hour: 17,
        minute: 0,
      );
    }
    if (!current.sleepDone) {
      await AzanNotificationService.scheduleAzkarSlotReminder(
        slot: AzkarSlot.sleep,
        hour: 22,
        minute: 30,
      );
    }
  }

  /// Loads the curated Azkary group (Morning / Evening / Sleep) with audio &
  /// virtues, falling back to `assets/azkar/azkar.json` if needed.
  Future<AzkarCategoryModel?> loadCategoryForSlot(AzkarSlot slot) async {
    try {
      final group = switch (slot) {
        AzkarSlot.morning => AzkarAudioGroup.morning,
        AzkarSlot.evening => AzkarAudioGroup.evening,
        AzkarSlot.sleep => AzkarAudioGroup.sleep,
      };
      final curated = await AzkarCategoryModel.loadCuratedGroup(group);
      if (curated.items.isNotEmpty) return curated;
    } catch (_) {
      // Fall back to Hisn Al-Muslim bundle below.
    }

    _cachedAzkar ??= await _loadAllAzkar();
    final targetId = slot == AzkarSlot.sleep ? 2 : 1;
    for (final cat in _cachedAzkar!) {
      if (cat.id == targetId) return cat;
    }
    return _cachedAzkar!.isNotEmpty ? _cachedAzkar!.first : null;
  }

  Future<List<AzkarCategoryModel>> _loadAllAzkar() async {
    final raw = await rootBundle.loadString('assets/azkar/azkar.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(AzkarCategoryModel.fromJson)
        .toList();
  }
}
