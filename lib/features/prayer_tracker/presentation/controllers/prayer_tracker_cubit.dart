import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/azan_notification_service.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/location_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/features/home/domain/use_cases/get_day_prayer_times_use_case.dart';
import 'package:mohtadon/features/prayer_tracker/data/models/salah_item_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrayerTrackerState extends Equatable {
  const PrayerTrackerState({
    required this.selectedDate,
    this.weekDays = const [],
    this.prayers = const [],
    this.performedCount = 0,
    this.isLoading = false,
    this.azanEnabled = true,
    this.errorMessage,
  });

  final DateTime selectedDate;
  final List<DateTime> weekDays;
  final List<SalahItemModel> prayers;
  final int performedCount;
  final bool isLoading;
  final bool azanEnabled;
  final String? errorMessage;

  PrayerTrackerState copyWith({
    DateTime? selectedDate,
    List<DateTime>? weekDays,
    List<SalahItemModel>? prayers,
    int? performedCount,
    bool? isLoading,
    bool? azanEnabled,
    String? errorMessage,
  }) {
    return PrayerTrackerState(
      selectedDate: selectedDate ?? this.selectedDate,
      weekDays: weekDays ?? this.weekDays,
      prayers: prayers ?? this.prayers,
      performedCount: performedCount ?? this.performedCount,
      isLoading: isLoading ?? this.isLoading,
      azanEnabled: azanEnabled ?? this.azanEnabled,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    selectedDate,
    weekDays,
    prayers,
    performedCount,
    isLoading,
    azanEnabled,
    errorMessage,
  ];
}

class PrayerTrackerCubit extends Cubit<PrayerTrackerState> {
  PrayerTrackerCubit({Dio? dio})
    : _dio = dio ?? Dio(),
      super(
        PrayerTrackerState(
          selectedDate: _stripTime(DateTime.now()),
          weekDays: _buildWeekDays(_stripTime(DateTime.now())),
        ),
      );

  final Dio _dio;
  GetDayPrayerTimesResponse? _todayTimings;

  static DateTime _stripTime(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  /// A prayer can only be marked as performed once its time has arrived/passed.
  static bool canMarkPrayer({
    required DateTime selectedDate,
    required String rawPrayerTime,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final today = _stripTime(current);
    final cleanDate = _stripTime(selectedDate);

    if (cleanDate.isBefore(today)) return true;
    if (cleanDate.isAfter(today)) return false;

    final prayerDateTime = AppConstants.parsePrayerTime(
      rawPrayerTime,
      cleanDate,
    );
    if (prayerDateTime == null) return false;
    return !current.isBefore(prayerDateTime);
  }

  static List<DateTime> _buildWeekDays(DateTime anchor) {
    // Sunday = 0 .. Saturday = 6 (DateTime.sunday == 7 -> offset 0)
    final daysFromSunday = anchor.weekday % 7;
    final sunday = anchor.subtract(Duration(days: daysFromSunday));
    return List<DateTime>.generate(7, (i) => sunday.add(Duration(days: i)));
  }

  Future<void> init() async {
    final enabled = await AzanNotificationService.isEnabled();
    emit(state.copyWith(azanEnabled: enabled));
    await selectDate(state.selectedDate);
  }

  Future<void> shiftWeek(int weeksDelta) async {
    final nextDate = state.selectedDate.add(Duration(days: weeksDelta * 7));
    emit(
      state.copyWith(
        selectedDate: nextDate,
        weekDays: _buildWeekDays(nextDate),
      ),
    );
    await selectDate(nextDate);
  }

  Future<void> selectDate(DateTime date) async {
    final cleanDate = _stripTime(date);
    final now = DateTime.now();
    final today = _stripTime(now);

    emit(
      state.copyWith(
        selectedDate: cleanDate,
        weekDays: _buildWeekDays(cleanDate),
        isLoading: true,
      ),
    );

    try {
      final coords = await LocationService.getCoordinatesOrDefault();
      final dateParam = DateFormat('dd-MM-yyyy').format(cleanDate);
      final response = await _dio.get<Map<String, dynamic>>(
        'https://api.aladhan.com/v1/timings/$dateParam',
        queryParameters: {
          'latitude': coords.latitude,
          'longitude': coords.longitude,
          'method': 4,
        },
      );
      final timings = GetDayPrayerTimesResponse.fromJson(
        response.data ?? const <String, dynamic>{},
      );
      if (cleanDate == today) {
        _todayTimings = timings;
      }

      final prefs = await SharedPreferences.getInstance();
      final dateKey = DateFormat('yyyy-MM-dd').format(cleanDate);

      String formatTime(String raw) {
        final parsed = AppConstants.parsePrayerTime(raw, cleanDate);
        if (parsed == null) return AppConstants.cleanPrayerTime(raw);
        return DateFormat('hh:mm a', 'ar').format(parsed);
      }

      final items = [
        SalahItemModel(
          key: 'fajr',
          arabicName: 'الفجر',
          time: formatTime(timings.fajr),
          isPerformed: prefs.getBool('prayer_${dateKey}_fajr') ?? false,
          isEditable: canMarkPrayer(
            selectedDate: cleanDate,
            rawPrayerTime: timings.fajr,
            now: now,
          ),
        ),
        SalahItemModel(
          key: 'dhuhr',
          arabicName: 'الظهر',
          time: formatTime(timings.dhuhr),
          isPerformed: prefs.getBool('prayer_${dateKey}_dhuhr') ?? false,
          isEditable: canMarkPrayer(
            selectedDate: cleanDate,
            rawPrayerTime: timings.dhuhr,
            now: now,
          ),
        ),
        SalahItemModel(
          key: 'asr',
          arabicName: 'العصر',
          time: formatTime(timings.asr),
          isPerformed: prefs.getBool('prayer_${dateKey}_asr') ?? false,
          isEditable: canMarkPrayer(
            selectedDate: cleanDate,
            rawPrayerTime: timings.asr,
            now: now,
          ),
        ),
        SalahItemModel(
          key: 'maghrib',
          arabicName: 'المغرب',
          time: formatTime(timings.maghrib),
          isPerformed: prefs.getBool('prayer_${dateKey}_maghrib') ?? false,
          isEditable: canMarkPrayer(
            selectedDate: cleanDate,
            rawPrayerTime: timings.maghrib,
            now: now,
          ),
        ),
        SalahItemModel(
          key: 'isha',
          arabicName: 'العشاء',
          time: formatTime(timings.isha),
          isPerformed: prefs.getBool('prayer_${dateKey}_isha') ?? false,
          isEditable: canMarkPrayer(
            selectedDate: cleanDate,
            rawPrayerTime: timings.isha,
            now: now,
          ),
        ),
      ];

      emit(
        state.copyWith(
          prayers: items,
          performedCount: items.where((p) => p.isPerformed).length,
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'تعذر تحميل مواقيت الصلاة. تحقق من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  Future<void> togglePrayer(String prayerKey) async {
    final targetIndex = state.prayers.indexWhere((p) => p.key == prayerKey);
    if (targetIndex < 0) return;
    final current = state.prayers[targetIndex];
    if (!current.isEditable) return;

    final nextVal = !current.isPerformed;
    final prefs = await SharedPreferences.getInstance();
    final dateKey = DateFormat('yyyy-MM-dd').format(state.selectedDate);
    await prefs.setBool('prayer_${dateKey}_$prayerKey', nextVal);

    final updated = List<SalahItemModel>.from(state.prayers);
    updated[targetIndex] = current.copyWith(isPerformed: nextVal);
    emit(
      state.copyWith(
        prayers: updated,
        performedCount: updated.where((p) => p.isPerformed).length,
      ),
    );
    if (di.isRegistered<DailyHabitsService>()) {
      await di<DailyHabitsService>().refreshTodayPrayersCount();
    }
  }

  Future<void> toggleAzanNotifications(bool enabled) async {
    await AzanNotificationService.setEnabled(enabled);
    if (enabled && _todayTimings != null) {
      await AzanNotificationService.scheduleDailyPrayers(_todayTimings!);
    }
    emit(state.copyWith(azanEnabled: enabled));
  }

  Future<void> rescheduleAzan() async {
    if (_todayTimings != null) {
      await AzanNotificationService.scheduleDailyPrayers(_todayTimings!);
    }
    await selectDate(state.selectedDate);
  }
}
