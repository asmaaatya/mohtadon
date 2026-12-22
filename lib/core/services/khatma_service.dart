import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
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
  static const String _prefKey = 'khatma_plan_v1';

  final ValueNotifier<KhatmaPlanModel> plan = ValueNotifier(
    const KhatmaPlanModel(),
  );

  bool _loaded = false;

  static String formatDateKey(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  Future<void> init() async {
    if (_loaded) {
      await _syncForToday();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        plan.value = KhatmaPlanModel.fromJson(map);
      } catch (_) {
        plan.value = const KhatmaPlanModel();
      }
    }
    _loaded = true;
    await _syncForToday();
  }

  Future<void> _syncForToday() async {
    final todayKey = formatDateKey(DateTime.now());
    final current = plan.value;
    if (!current.isActive) return;

    if (current.todayDateKey != todayKey) {
      // Check if streak was broken (more than 1 day gap since lastCompletedWirdDate)
      var updatedStreak = current.streakDays;
      if (current.lastCompletedWirdDate.isNotEmpty) {
        final yesterdayKey = formatDateKey(
          DateTime.now().subtract(const Duration(days: 1)),
        );
        if (current.lastCompletedWirdDate != todayKey &&
            current.lastCompletedWirdDate != yesterdayKey) {
          updatedStreak = 0;
        }
      }

      final synced = current.copyWith(
        todayDateKey: todayKey,
        todayPagesRead: const [],
        streakDays: updatedStreak,
      );
      await _persist(synced);
    }
  }

  Future<void> startNewPlan({
    required int dailyPagesTarget,
    int startPage = 1,
    bool reminderEnabled = false,
    int reminderHour = 20,
    int reminderMinute = 0,
  }) async {
    final todayKey = formatDateKey(DateTime.now());
    final safeStart = startPage.clamp(1, AppConstants.totalQuranPages);
    final safeDaily = dailyPagesTarget.clamp(1, 604);

    final next = KhatmaPlanModel(
      isActive: true,
      dailyPagesTarget: safeDaily,
      startPage: safeStart,
      currentPage: safeStart,
      completedPagesCount: 0,
      todayDateKey: todayKey,
      todayPagesRead: const [],
      streakDays: plan.value.streakDays,
      lastCompletedWirdDate: plan.value.lastCompletedWirdDate,
      completedKhatmasCount: plan.value.completedKhatmasCount,
      startDateKey: todayKey,
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    await _persist(next);
    await _syncReminderNotification(next);
  }

  Future<void> updateDailyTarget(int dailyPagesTarget) async {
    final current = plan.value;
    if (!current.isActive) return;
    final updated = current.copyWith(
      dailyPagesTarget: dailyPagesTarget.clamp(1, 604),
    );
    await _persist(updated);
  }

  Future<void> updateReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final updated = plan.value.copyWith(
      reminderEnabled: enabled,
      reminderHour: hour ?? plan.value.reminderHour,
      reminderMinute: minute ?? plan.value.reminderMinute,
    );
    await _persist(updated);
    await _syncReminderNotification(updated);
  }

  Future<void> resetPlan() async {
    final updated = KhatmaPlanModel(
      isActive: false,
      completedKhatmasCount: plan.value.completedKhatmasCount,
      streakDays: plan.value.streakDays,
      lastCompletedWirdDate: plan.value.lastCompletedWirdDate,
    );
    await _persist(updated);
    await AzanNotificationService.cancelWirdReminder();
  }

  /// Marks [pageNumber] as read for today's Wird and advances Khatma progress.
  Future<WirdMarkResult> markPageRead(int pageNumber) async {
    await _syncForToday();
    final current = plan.value;
    if (!current.isActive) return const WirdMarkResult();

    final safePage = pageNumber.clamp(1, AppConstants.totalQuranPages);
    final todayKey = formatDateKey(DateTime.now());
    final alreadyCompletedToday = current.isTodayWirdCompleted;
    final alreadyCompletedKhatma = current.isKhatmaCompleted;

    final updatedTodayPages = List<int>.from(current.todayPagesRead);
    if (!updatedTodayPages.contains(safePage)) {
      updatedTodayPages.add(safePage);
    }

    // Advance currentPage & completedPagesCount when reading from/past currentPage
    var nextCurrentPage = current.currentPage;
    var nextCompletedCount = current.completedPagesCount;

    if (safePage >= current.startPage) {
      final expectedCompleted = (safePage - current.startPage + 1).clamp(
        0,
        current.totalPagesToRead,
      );
      if (expectedCompleted > nextCompletedCount) {
        nextCompletedCount = expectedCompleted;
      }
      if (safePage >= nextCurrentPage) {
        nextCurrentPage = (safePage + 1).clamp(1, AppConstants.totalQuranPages);
      }
    }

    final nowCompletedToday =
        updatedTodayPages.length >= current.dailyPagesTarget;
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
      currentPage: nextCurrentPage,
      completedPagesCount: nextCompletedCount,
      todayDateKey: todayKey,
      todayPagesRead: updatedTodayPages,
      streakDays: nextStreak,
      lastCompletedWirdDate: nextLastWirdDate,
      completedKhatmasCount: nextCompletedKhatmas,
    );

    await _persist(updated);

    return WirdMarkResult(
      justCompletedTodayWird: justCompletedToday,
      justCompletedKhatma: justCompletedKhatma,
    );
  }

  /// Convenience action to mark all remaining pages of today's Wird complete at once.
  Future<WirdMarkResult> completeTodayWird() async {
    await _syncForToday();
    final current = plan.value;
    if (!current.isActive) return const WirdMarkResult();

    var result = const WirdMarkResult();
    final remaining = current.todayRemainingPages;
    if (remaining <= 0) return result;

    final start = current.currentPage;
    for (var i = 0; i < remaining; i++) {
      final targetPage = (start + i).clamp(1, AppConstants.totalQuranPages);
      final stepResult = await markPageRead(targetPage);
      result = WirdMarkResult(
        justCompletedTodayWird:
            result.justCompletedTodayWird || stepResult.justCompletedTodayWird,
        justCompletedKhatma:
            result.justCompletedKhatma || stepResult.justCompletedKhatma,
      );
      if (targetPage == AppConstants.totalQuranPages) break;
    }
    return result;
  }

  Future<void> _persist(KhatmaPlanModel model) async {
    plan.value = model;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(model.toJson()));
  }

  Future<void> _syncReminderNotification(KhatmaPlanModel model) async {
    if (model.isActive && model.reminderEnabled) {
      await AzanNotificationService.scheduleWirdReminder(
        hour: model.reminderHour,
        minute: model.reminderMinute,
        dailyPages: model.dailyPagesTarget,
      );
    } else {
      await AzanNotificationService.cancelWirdReminder();
    }
  }
}
