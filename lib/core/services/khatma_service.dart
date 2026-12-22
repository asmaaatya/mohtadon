import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mohtadon/core/services/azan_notification_service.dart';
import 'package:mohtadon/features/quran/data/models/khatma_plan_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WirdMarkResult {
  const WirdMarkResult({
    this.justCompletedTodayWird = false,
    this.justCompletedKhatma = false,
  });

  final bool justCompletedTodayWird;
  final bool justCompletedKhatma;
}

class KhatmaService {
  static const String _legacyPrefKey = 'khatma_plan_v1';
  static const String _prefPlansKey = 'khatma_plans_v2';

  final ValueNotifier<Map<KhatmaType, KhatmaPlanModel>> plans = ValueNotifier({
    KhatmaType.tilawah: const KhatmaPlanModel(type: KhatmaType.tilawah),
    KhatmaType.hifz: const KhatmaPlanModel(
      type: KhatmaType.hifz,
      unit: KhatmaUnit.ayat,
      dailyPagesTarget: 5,
    ),
    KhatmaType.murajaah: const KhatmaPlanModel(
      type: KhatmaType.murajaah,
      unit: KhatmaUnit.rub,
      dailyPagesTarget: 4,
    ),
  });

  /// Convenience primary plan notifier (defaults to first active plan or Tilawah).
  final ValueNotifier<KhatmaPlanModel> plan = ValueNotifier(
    const KhatmaPlanModel(),
  );

  bool _loaded = false;

  static String formatDateKey(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  KhatmaPlanModel planFor(KhatmaType type) =>
      plans.value[type] ?? KhatmaPlanModel(type: type);

  List<KhatmaPlanModel> get activePlans =>
      KhatmaType.values.map(planFor).where((p) => p.isActive).toList();

  Future<void> init() async {
    if (_loaded) {
      await _syncAllForToday();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final rawV2 = prefs.getString(_prefPlansKey);
    final loadedMap = Map<KhatmaType, KhatmaPlanModel>.from(plans.value);

    if (rawV2 != null && rawV2.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawV2) as Map<String, dynamic>;
        for (final type in KhatmaType.values) {
          final entry = decoded[type.name];
          if (entry is Map<String, dynamic>) {
            loadedMap[type] = KhatmaPlanModel.fromJson(
              entry,
            ).copyWith(type: type);
          }
        }
      } catch (_) {
        // Keep defaults on corrupted cache
      }
    } else {
      // Migrate legacy single Tilawah plan cleanly
      final rawLegacy = prefs.getString(_legacyPrefKey);
      if (rawLegacy != null && rawLegacy.isNotEmpty) {
        try {
          final map = jsonDecode(rawLegacy) as Map<String, dynamic>;
          loadedMap[KhatmaType.tilawah] = KhatmaPlanModel.fromJson(
            map,
          ).copyWith(type: KhatmaType.tilawah);
        } catch (_) {}
      }
    }

    plans.value = loadedMap;
    _updatePrimaryPlan();
    _loaded = true;
    await _syncAllForToday();
  }

  Future<void> _syncAllForToday() async {
    final todayKey = formatDateKey(DateTime.now());
    final yesterdayKey = formatDateKey(
      DateTime.now().subtract(const Duration(days: 1)),
    );
    var changed = false;
    final updatedMap = Map<KhatmaType, KhatmaPlanModel>.from(plans.value);

    for (final type in KhatmaType.values) {
      final current = updatedMap[type]!;
      if (!current.isActive) continue;
      if (current.todayDateKey != todayKey) {
        var updatedStreak = current.streakDays;
        if (current.lastCompletedWirdDate.isNotEmpty &&
            current.lastCompletedWirdDate != todayKey &&
            current.lastCompletedWirdDate != yesterdayKey) {
          updatedStreak = 0;
        }
        updatedMap[type] = current.copyWith(
          todayDateKey: todayKey,
          todayPagesRead: const [],
          streakDays: updatedStreak,
        );
        changed = true;
      }
    }

    if (changed) {
      await _persistMap(updatedMap);
    }
  }

  Future<void> startNewPlan({
    KhatmaType type = KhatmaType.tilawah,
    KhatmaUnit unit = KhatmaUnit.pages,
    required int dailyPagesTarget,
    int startPage = 1,
    bool reminderEnabled = false,
    int reminderHour = 20,
    int reminderMinute = 0,
  }) async {
    final todayKey = formatDateKey(DateTime.now());
    final maxTotal = KhatmaPlanModel.maxTotalForUnit(unit);
    final safeStart = startPage.clamp(1, maxTotal);
    final safeDaily = dailyPagesTarget.clamp(1, maxTotal);
    final prev = planFor(type);

    final next = KhatmaPlanModel(
      type: type,
      unit: unit,
      isActive: true,
      dailyPagesTarget: safeDaily,
      startPage: safeStart,
      currentPage: safeStart,
      completedPagesCount: 0,
      todayDateKey: todayKey,
      todayPagesRead: const [],
      streakDays: prev.streakDays,
      lastCompletedWirdDate: prev.lastCompletedWirdDate,
      completedKhatmasCount: prev.completedKhatmasCount,
      startDateKey: todayKey,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    final updatedMap = Map<KhatmaType, KhatmaPlanModel>.from(plans.value)
      ..[type] = next;
    await _persistMap(updatedMap);
    await _syncReminderNotification(next);
  }

  Future<void> updateReminder({
    KhatmaType type = KhatmaType.tilawah,
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final current = planFor(type);
    final updated = current.copyWith(
      reminderEnabled: enabled,
      reminderHour: hour ?? current.reminderHour,
      reminderMinute: minute ?? current.reminderMinute,
    );
    final updatedMap = Map<KhatmaType, KhatmaPlanModel>.from(plans.value)
      ..[type] = updated;
    await _persistMap(updatedMap);
    await _syncReminderNotification(updated);
  }

  Future<void> resetPlan({KhatmaType type = KhatmaType.tilawah}) async {
    final prev = planFor(type);
    final updated = KhatmaPlanModel(
      type: type,
      unit: prev.unit,
      dailyPagesTarget: KhatmaPlanModel.defaultDailyTarget(type, prev.unit),
      isActive: false,
      completedKhatmasCount: prev.completedKhatmasCount,
      streakDays: prev.streakDays,
      lastCompletedWirdDate: prev.lastCompletedWirdDate,
    );
    final updatedMap = Map<KhatmaType, KhatmaPlanModel>.from(plans.value)
      ..[type] = updated;
    await _persistMap(updatedMap);
    if (activePlans.every((p) => !p.reminderEnabled)) {
      await AzanNotificationService.cancelWirdReminder();
    }
  }

  /// Marks a single unit position (page number, aya ID, or rub number) complete.
  Future<WirdMarkResult> markUnitItemCompleted(
    int itemPosition, {
    KhatmaType type = KhatmaType.tilawah,
  }) async {
    await _syncAllForToday();
    final current = planFor(type);
    if (!current.isActive) return const WirdMarkResult();

    final maxTotal = current.maxTotalUnits;
    final safePos = itemPosition.clamp(1, maxTotal);
    final todayKey = formatDateKey(DateTime.now());
    final alreadyCompletedToday = current.isTodayWirdCompleted;
    final alreadyCompletedKhatma = current.isKhatmaCompleted;

    final updatedTodayItems = List<int>.from(current.todayPagesRead);
    if (!updatedTodayItems.contains(safePos)) {
      updatedTodayItems.add(safePos);
    }

    var nextCurrentPos = current.currentPage;
    var nextCompletedCount = current.completedPagesCount;

    if (safePos >= current.startPage) {
      final expectedCompleted = (safePos - current.startPage + 1).clamp(
        0,
        current.totalPagesToRead,
      );
      if (expectedCompleted > nextCompletedCount) {
        nextCompletedCount = expectedCompleted;
      }
      if (safePos >= nextCurrentPos) {
        nextCurrentPos = (safePos + 1).clamp(1, maxTotal);
      }
    }

    final nowCompletedToday =
        updatedTodayItems.length >= current.dailyPagesTarget;
    final justCompletedToday = !alreadyCompletedToday && nowCompletedToday;

    var nextStreak = current.streakDays;
    var nextLastWirdDate = current.lastCompletedWirdDate;
    if (justCompletedToday && nextLastWirdDate != todayKey) {
      final yesterdayKey = formatDateKey(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      nextStreak = nextLastWirdDate == yesterdayKey ? nextStreak + 1 : 1;
      nextLastWirdDate = todayKey;
    }

    final nowCompletedKhatma = nextCompletedCount >= current.totalPagesToRead;
    final justCompletedKhatma = !alreadyCompletedKhatma && nowCompletedKhatma;

    var nextCompletedKhatmas = current.completedKhatmasCount;
    if (justCompletedKhatma) {
      nextCompletedKhatmas += 1;
    }

    final updated = current.copyWith(
      currentPage: nextCurrentPos,
      completedPagesCount: nextCompletedCount,
      todayDateKey: todayKey,
      todayPagesRead: updatedTodayItems,
      streakDays: nextStreak,
      lastCompletedWirdDate: nextLastWirdDate,
      completedKhatmasCount: nextCompletedKhatmas,
    );

    final updatedMap = Map<KhatmaType, KhatmaPlanModel>.from(plans.value)
      ..[type] = updated;
    await _persistMap(updatedMap);

    return WirdMarkResult(
      justCompletedTodayWird: justCompletedToday,
      justCompletedKhatma: justCompletedKhatma,
    );
  }

  /// Convenience for marking a Mushaf page read (updates a pages-based plan).
  Future<WirdMarkResult> markPageRead(
    int pageNumber, {
    KhatmaType? type,
  }) async {
    final targetType = type ?? _findActivePagesPlanType();
    if (targetType == null) return const WirdMarkResult();
    final target = planFor(targetType);
    if (!target.isActive || target.unit != KhatmaUnit.pages) {
      return const WirdMarkResult();
    }
    return markUnitItemCompleted(pageNumber, type: targetType);
  }

  /// Advances the given plan by [count] units (e.g., +1 ayah, +1 rub, +1 page).
  Future<WirdMarkResult> advanceByUnits({
    required KhatmaType type,
    int count = 1,
  }) async {
    await _syncAllForToday();
    final current = planFor(type);
    if (!current.isActive || count <= 0) return const WirdMarkResult();

    var result = const WirdMarkResult();
    final start = current.currentPage;
    for (var i = 0; i < count; i++) {
      final pos = (start + i).clamp(1, current.maxTotalUnits);
      final step = await markUnitItemCompleted(pos, type: type);
      result = WirdMarkResult(
        justCompletedTodayWird:
            result.justCompletedTodayWird || step.justCompletedTodayWird,
        justCompletedKhatma:
            result.justCompletedKhatma || step.justCompletedKhatma,
      );
      if (pos == current.maxTotalUnits) break;
    }
    return result;
  }

  /// Marks all remaining units of today's Wird complete at once.
  Future<WirdMarkResult> completeTodayWird({
    KhatmaType type = KhatmaType.tilawah,
  }) async {
    await _syncAllForToday();
    final current = planFor(type);
    if (!current.isActive || current.todayRemainingPages <= 0) {
      return const WirdMarkResult();
    }
    return advanceByUnits(type: type, count: current.todayRemainingPages);
  }

  KhatmaType? _findActivePagesPlanType() {
    for (final type in KhatmaType.values) {
      final p = planFor(type);
      if (p.isActive && p.unit == KhatmaUnit.pages) return type;
    }
    return null;
  }

  void _updatePrimaryPlan() {
    final active = activePlans;
    plan.value = active.isNotEmpty ? active.first : planFor(KhatmaType.tilawah);
  }

  Future<void> _persistMap(Map<KhatmaType, KhatmaPlanModel> map) async {
    plans.value = map;
    _updatePrimaryPlan();
    final prefs = await SharedPreferences.getInstance();
    final encoded = {
      for (final entry in map.entries) entry.key.name: entry.value.toJson(),
    };
    await prefs.setString(_prefPlansKey, jsonEncode(encoded));
  }

  Future<void> _syncReminderNotification(KhatmaPlanModel model) async {
    if (model.isActive && model.reminderEnabled) {
      await AzanNotificationService.scheduleWirdReminder(
        hour: model.reminderHour,
        minute: model.reminderMinute,
        dailyPages: model.dailyPagesTarget,
      );
    } else if (activePlans.every((p) => !p.reminderEnabled)) {
      await AzanNotificationService.cancelWirdReminder();
    }
  }
}
