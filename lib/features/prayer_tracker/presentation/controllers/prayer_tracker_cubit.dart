import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/azan_notification_service.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/location_service.dart';
import 'package:mohtadon/core/services/prayer_timings_cache.dart';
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
    this.isLoading = true,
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
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
            ),
          ),
      super(
        PrayerTrackerState(
          selectedDate: _stripTime(DateTime.now()),
          weekDays: _buildWeekDays(_stripTime(DateTime.now())),
        ),
      );

  final Dio _dio;
  GetDayPrayerTimesResponse? _todayTimings;
  GetDayPrayerTimesResponse? _lastSelectedTimings;
  bool _initialized = false;
  int _requestSeq = 0;

  String? get todayMaghribRaw => _todayTimings?.maghrib;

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

  void _safeEmit(PrayerTrackerState next) {
    if (!isClosed) emit(next);
  }

  Future<void> init() async {
    _initialized = true;
    final enabled = await AzanNotificationService.isEnabled();
    _safeEmit(state.copyWith(azanEnabled: enabled));
    await selectDate(state.selectedDate);
  }

  /// Called when the Prayer Tracker tab becomes visible in MainShellScreen.
  /// Ensures first-time load happens cleanly and refreshes editable/performed
  /// prayer statuses if time has progressed.
  Future<void> onTabVisible() async {
    if (!_initialized) {
      await init();
      return;
    }

    if (!state.isLoading &&
        (state.prayers.isEmpty || state.errorMessage != null)) {
      await selectDate(state.selectedDate);
      return;
    }

    if (!state.isLoading && _lastSelectedTimings != null) {
      final prefs = await SharedPreferences.getInstance();
      final items = _buildSalahItems(
        timings: _lastSelectedTimings!,
        cleanDate: state.selectedDate,
        now: DateTime.now(),
        prefs: prefs,
      );
      _safeEmit(
        state.copyWith(
          prayers: items,
          performedCount: items.where((p) => p.isPerformed).length,
        ),
      );
    }
  }

  Future<void> shiftWeek(int weeksDelta) async {
    final nextDate = state.selectedDate.add(Duration(days: weeksDelta * 7));
    _safeEmit(
      state.copyWith(
        selectedDate: nextDate,
        weekDays: _buildWeekDays(nextDate),
      ),
    );
    await selectDate(nextDate);
  }

  Future<void> selectDate(DateTime date, {bool forceRefresh = false}) async {
    final seq = ++_requestSeq;
    final cleanDate = _stripTime(date);
    final now = DateTime.now();
    final today = _stripTime(now);

    _safeEmit(
      state.copyWith(
        selectedDate: cleanDate,
        weekDays: _buildWeekDays(cleanDate),
        isLoading: true,
      ),
    );

    try {
      final coords = await LocationService.getCoordinatesOrDefault();
      if (seq != _requestSeq || isClosed) return;

      GetDayPrayerTimesResponse? timings;
      if (!forceRefresh) {
        timings = await PrayerTimingsCache.load(
          date: cleanDate,
          latitude: coords.latitude,
          longitude: coords.longitude,
        );
      }

      if (timings == null) {
        final dateParam = DateFormat('dd-MM-yyyy').format(cleanDate);
        final response = await _dio.get<Map<String, dynamic>>(
          'https://api.aladhan.com/v1/timings/$dateParam',
          queryParameters: {
            'latitude': coords.latitude,
            'longitude': coords.longitude,
            'method': 4,
          },
        );
        if (seq != _requestSeq || isClosed) return;

        final parsed = GetDayPrayerTimesResponse.fromJson(
          response.data ?? const <String, dynamic>{},
        );
        if (parsed.fajr.isEmpty || parsed.isha.isEmpty) {
          throw Exception('Empty prayer timings response');
        }
        timings = parsed;
        await PrayerTimingsCache.save(
          date: cleanDate,
          latitude: coords.latitude,
          longitude: coords.longitude,
          timings: timings,
        );
      }

      if (seq != _requestSeq || isClosed) return;

      if (cleanDate == today) {
        _todayTimings = timings;
      }
      _lastSelectedTimings = timings;

      final prefs = await SharedPreferences.getInstance();
      if (seq != _requestSeq || isClosed) return;

      final items = _buildSalahItems(
        timings: timings,
        cleanDate: cleanDate,
        now: now,
        prefs: prefs,
      );

      _safeEmit(
        state.copyWith(
          prayers: items,
          performedCount: items.where((p) => p.isPerformed).length,
          isLoading: false,
        ),
      );
    } catch (_) {
      if (seq != _requestSeq || isClosed) return;
      _safeEmit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'تعذر تحميل مواقيت الصلاة. تحقق من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  List<SalahItemModel> _buildSalahItems({
    required GetDayPrayerTimesResponse timings,
    required DateTime cleanDate,
    required DateTime now,
    required SharedPreferences prefs,
  }) {
    final dateKey = DateFormat('yyyy-MM-dd').format(cleanDate);

    String formatTime(String raw) {
      final parsed = AppConstants.parsePrayerTime(raw, cleanDate);
      if (parsed == null) return AppConstants.cleanPrayerTime(raw);
      return DateFormat('hh:mm a', 'ar').format(parsed);
    }

    return [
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
    _safeEmit(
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
    _safeEmit(state.copyWith(azanEnabled: enabled));
  }

  Future<void> rescheduleAzan() async {
    if (_todayTimings != null) {
      await AzanNotificationService.scheduleDailyPrayers(_todayTimings!);
    }
    await selectDate(state.selectedDate, forceRefresh: true);
  }
}
