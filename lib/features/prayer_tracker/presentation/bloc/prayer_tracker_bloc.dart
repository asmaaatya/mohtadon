import 'dart:async';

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

sealed class PrayerTrackerEvent extends Equatable {
  const PrayerTrackerEvent();

  @override
  List<Object?> get props => [];
}

final class PrayerTrackerInitialized extends PrayerTrackerEvent {
  const PrayerTrackerInitialized({this.completer});

  final Completer<void>? completer;
}

final class PrayerTrackerTabVisible extends PrayerTrackerEvent {
  const PrayerTrackerTabVisible({this.completer});

  final Completer<void>? completer;
}

final class PrayerTrackerDateSelected extends PrayerTrackerEvent {
  const PrayerTrackerDateSelected(
    this.date, {
    this.forceRefresh = false,
    this.completer,
  });

  final DateTime date;
  final bool forceRefresh;
  final Completer<void>? completer;

  @override
  List<Object?> get props => [date, forceRefresh];
}

final class PrayerTrackerWeekShifted extends PrayerTrackerEvent {
  const PrayerTrackerWeekShifted(this.weeksDelta);

  final int weeksDelta;

  @override
  List<Object?> get props => [weeksDelta];
}

final class PrayerTrackerPrayerToggled extends PrayerTrackerEvent {
  const PrayerTrackerPrayerToggled(this.prayerKey);

  final String prayerKey;

  @override
  List<Object?> get props => [prayerKey];
}

final class PrayerTrackerAzanToggled extends PrayerTrackerEvent {
  const PrayerTrackerAzanToggled({required this.enabled});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class PrayerTrackerAzanRescheduled extends PrayerTrackerEvent {
  const PrayerTrackerAzanRescheduled({this.completer});

  final Completer<void>? completer;
}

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

class PrayerTrackerBloc extends Bloc<PrayerTrackerEvent, PrayerTrackerState> {
  PrayerTrackerBloc({Dio? dio})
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
      ) {
    on<PrayerTrackerInitialized>(_onInitialized);
    on<PrayerTrackerTabVisible>(_onTabVisible);
    on<PrayerTrackerDateSelected>(_onDateSelected);
    on<PrayerTrackerWeekShifted>(_onWeekShifted);
    on<PrayerTrackerPrayerToggled>(_onPrayerToggled);
    on<PrayerTrackerAzanToggled>(_onAzanToggled);
    on<PrayerTrackerAzanRescheduled>(_onAzanRescheduled);
  }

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

  void _complete(Completer<void>? completer) {
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  Future<void> _onInitialized(
    PrayerTrackerInitialized event,
    Emitter<PrayerTrackerState> emit,
  ) async {
    try {
      _initialized = true;
      final enabled = await AzanNotificationService.isEnabled();
      emit(state.copyWith(azanEnabled: enabled));
      await _loadDate(state.selectedDate, emit: emit);
    } finally {
      _complete(event.completer);
    }
  }

  Future<void> _onTabVisible(
    PrayerTrackerTabVisible event,
    Emitter<PrayerTrackerState> emit,
  ) async {
    try {
      if (!_initialized) {
        _initialized = true;
        final enabled = await AzanNotificationService.isEnabled();
        emit(state.copyWith(azanEnabled: enabled));
        await _loadDate(state.selectedDate, emit: emit);
        return;
      }

      if (!state.isLoading &&
          (state.prayers.isEmpty || state.errorMessage != null)) {
        await _loadDate(state.selectedDate, emit: emit);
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
        emit(
          state.copyWith(
            prayers: items,
            performedCount: items.where((p) => p.isPerformed).length,
          ),
        );
      }
    } finally {
      _complete(event.completer);
    }
  }

  Future<void> _onWeekShifted(
    PrayerTrackerWeekShifted event,
    Emitter<PrayerTrackerState> emit,
  ) async {
    final nextDate = state.selectedDate.add(
      Duration(days: event.weeksDelta * 7),
    );
    emit(
      state.copyWith(
        selectedDate: nextDate,
        weekDays: _buildWeekDays(nextDate),
      ),
    );
    await _loadDate(nextDate, emit: emit);
  }

  Future<void> _onDateSelected(
    PrayerTrackerDateSelected event,
    Emitter<PrayerTrackerState> emit,
  ) async {
    try {
      await _loadDate(event.date, emit: emit, forceRefresh: event.forceRefresh);
    } finally {
      _complete(event.completer);
    }
  }

  Future<void> _loadDate(
    DateTime date, {
    required Emitter<PrayerTrackerState> emit,
    bool forceRefresh = false,
  }) async {
    final seq = ++_requestSeq;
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

      emit(
        state.copyWith(
          prayers: items,
          performedCount: items.where((p) => p.isPerformed).length,
          isLoading: false,
        ),
      );
    } catch (_) {
      if (seq != _requestSeq || isClosed) return;
      emit(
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

  Future<void> _onPrayerToggled(
    PrayerTrackerPrayerToggled event,
    Emitter<PrayerTrackerState> emit,
  ) async {
    final targetIndex = state.prayers.indexWhere(
      (p) => p.key == event.prayerKey,
    );
    if (targetIndex < 0) return;
    final current = state.prayers[targetIndex];
    if (!current.isEditable) return;

    final nextVal = !current.isPerformed;
    final prefs = await SharedPreferences.getInstance();
    final dateKey = DateFormat('yyyy-MM-dd').format(state.selectedDate);
    await prefs.setBool('prayer_${dateKey}_${event.prayerKey}', nextVal);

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

  Future<void> _onAzanToggled(
    PrayerTrackerAzanToggled event,
    Emitter<PrayerTrackerState> emit,
  ) async {
    await AzanNotificationService.setEnabled(event.enabled);
    if (event.enabled && _todayTimings != null) {
      await AzanNotificationService.scheduleDailyPrayers(_todayTimings!);
    }
    emit(state.copyWith(azanEnabled: event.enabled));
  }

  Future<void> _onAzanRescheduled(
    PrayerTrackerAzanRescheduled event,
    Emitter<PrayerTrackerState> emit,
  ) async {
    try {
      if (_todayTimings != null) {
        await AzanNotificationService.scheduleDailyPrayers(_todayTimings!);
      }
      await _loadDate(state.selectedDate, emit: emit, forceRefresh: true);
    } finally {
      _complete(event.completer);
    }
  }
}
