import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../home.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

final class HomeTodayContentRequested extends HomeEvent {
  const HomeTodayContentRequested();
}

final class HomePrayerTimesRequested extends HomeEvent {
  const HomePrayerTimesRequested();
}

final class HomeClockTicked extends HomeEvent {
  const HomeClockTicked();
}

final class HomeRequested extends HomeEvent {
  const HomeRequested();
}

class HomeState extends Equatable {
  const HomeState({
    this.pageState = PageState.init,
    this.failure,
    this.dayPrayerTimes,
    this.nextSalahName = '',
    this.nextSalahTime = '',
    this.currentTimeAndNextSalahTimeDifference = '',
    this.doYouPrayTheLastSalah = '',
    this.lastSalahKey = '',
    this.isLastSalahYesterday = false,
    this.thePercentageBetweenCurrentTimeAndNextSalahTime = '',
    this.currentDate = '',
    this.randomAya = '',
    this.randomDuaa = '',
  });

  final PageState pageState;
  final Failure? failure;
  final GetDayPrayerTimesResponse? dayPrayerTimes;
  final String nextSalahName;
  final String nextSalahTime;
  final String currentTimeAndNextSalahTimeDifference;
  final String doYouPrayTheLastSalah;
  final String lastSalahKey;
  final bool isLastSalahYesterday;
  final String thePercentageBetweenCurrentTimeAndNextSalahTime;
  final String currentDate;
  final String randomAya;
  final String randomDuaa;

  HomeState copyWith({
    PageState? pageState,
    Failure? failure,
    GetDayPrayerTimesResponse? dayPrayerTimes,
    String? nextSalahName,
    String? nextSalahTime,
    String? currentTimeAndNextSalahTimeDifference,
    String? doYouPrayTheLastSalah,
    String? lastSalahKey,
    bool? isLastSalahYesterday,
    String? thePercentageBetweenCurrentTimeAndNextSalahTime,
    String? currentDate,
    String? randomAya,
    String? randomDuaa,
  }) {
    return HomeState(
      pageState: pageState ?? this.pageState,
      failure: failure ?? this.failure,
      dayPrayerTimes: dayPrayerTimes ?? this.dayPrayerTimes,
      nextSalahName: nextSalahName ?? this.nextSalahName,
      nextSalahTime: nextSalahTime ?? this.nextSalahTime,
      currentTimeAndNextSalahTimeDifference:
          currentTimeAndNextSalahTimeDifference ??
          this.currentTimeAndNextSalahTimeDifference,
      doYouPrayTheLastSalah:
          doYouPrayTheLastSalah ?? this.doYouPrayTheLastSalah,
      lastSalahKey: lastSalahKey ?? this.lastSalahKey,
      isLastSalahYesterday: isLastSalahYesterday ?? this.isLastSalahYesterday,
      thePercentageBetweenCurrentTimeAndNextSalahTime:
          thePercentageBetweenCurrentTimeAndNextSalahTime ??
          this.thePercentageBetweenCurrentTimeAndNextSalahTime,
      currentDate: currentDate ?? this.currentDate,
      randomAya: randomAya ?? this.randomAya,
      randomDuaa: randomDuaa ?? this.randomDuaa,
    );
  }

  @override
  List<Object?> get props => [
    pageState,
    failure,
    dayPrayerTimes,
    nextSalahName,
    nextSalahTime,
    currentTimeAndNextSalahTimeDifference,
    doYouPrayTheLastSalah,
    lastSalahKey,
    isLastSalahYesterday,
    thePercentageBetweenCurrentTimeAndNextSalahTime,
    currentDate,
    randomAya,
    randomDuaa,
  ];
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this.getHomeUseCase, this.getDayPrayerTimesUseCase)
    : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeTodayContentRequested>(_onTodayContentRequested);
    on<HomePrayerTimesRequested>(_onPrayerTimesRequested);
    on<HomeClockTicked>(_onClockTicked);
    on<HomeRequested>(_onHomeRequested);
  }

  final GetDayPrayerTimesUseCase getDayPrayerTimesUseCase;
  final GetHomeUseCase getHomeUseCase;

  Timer? _timer;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    await _loadTodayContent(emit);
    await _loadDayPrayerTimes(emit);
    _startTimer();
  }

  Future<void> _onTodayContentRequested(
    HomeTodayContentRequested event,
    Emitter<HomeState> emit,
  ) async {
    await _loadTodayContent(emit);
  }

  Future<void> _onPrayerTimesRequested(
    HomePrayerTimesRequested event,
    Emitter<HomeState> emit,
  ) async {
    await _loadDayPrayerTimes(emit);
  }

  void _onClockTicked(HomeClockTicked event, Emitter<HomeState> emit) {
    _updateTimeAndPrayer(emit);
  }

  Future<void> _onHomeRequested(
    HomeRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(pageState: PageState.loading));
    try {
      final result = await getHomeUseCase(const GetHomeRequest(id: 1));
      result.fold(
        (failure) => emit(
          state.copyWith(
            pageState: PageState.errorWithSnackBar,
            failure: failure,
          ),
        ),
        (_) => emit(state.copyWith(pageState: PageState.success)),
      );
    } catch (_) {
      emit(state.copyWith(pageState: PageState.errorWithSnackBar));
    }
  }

  Future<void> _loadTodayContent(Emitter<HomeState> emit) async {
    try {
      final duaaString = await rootBundle.loadString('assets/duaa/duaa.json');
      final ayatString = await rootBundle.loadString('assets/quran/ayat.json');

      final duaaData = jsonDecode(duaaString)['data'] as List;
      final ayatData = jsonDecode(ayatString)['data'] as List;

      final random = Random();
      final randomDuaa =
          (duaaData[random.nextInt(duaaData.length)]['text'] ?? '').toString();
      final randomAya =
          (ayatData[random.nextInt(ayatData.length)]['text'] ?? '').toString();

      emit(state.copyWith(randomDuaa: randomDuaa, randomAya: randomAya));
      unawaited(
        HomeWidgetService.updateDailyInspiration(
          aya: randomAya,
          duaa: randomDuaa,
        ),
      );
    } catch (_) {
      // Ignore if assets missing or parsing fails
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed) {
        add(const HomeClockTicked());
      }
    });
    if (!isClosed) {
      add(const HomeClockTicked());
    }
  }

  void _updateTimeAndPrayer(Emitter<HomeState> emit) {
    final now = DateTime.now();
    final formatter = DateFormat('EEEE, d MMMM y', 'ar');
    final currentDateStr = formatter.format(now);

    if (state.dayPrayerTimes != null) {
      _calculateNextPrayer(now, state.dayPrayerTimes!, emit);
    } else {
      emit(state.copyWith(currentDate: currentDateStr));
    }
  }

  void _calculateNextPrayer(
    DateTime now,
    GetDayPrayerTimesResponse prayerTimes,
    Emitter<HomeState> emit,
  ) {
    final fajr = AppConstants.parsePrayerTime(prayerTimes.fajr, now);
    final dhuhr = AppConstants.parsePrayerTime(prayerTimes.dhuhr, now);
    final asr = AppConstants.parsePrayerTime(prayerTimes.asr, now);
    final maghrib = AppConstants.parsePrayerTime(prayerTimes.maghrib, now);
    final isha = AppConstants.parsePrayerTime(prayerTimes.isha, now);

    if (fajr == null ||
        dhuhr == null ||
        asr == null ||
        maghrib == null ||
        isha == null) {
      return;
    }

    var nextName = '';
    DateTime? nextTime;
    var lastPrayerName = '';
    var lastPrayerKey = '';
    var isLastYesterday = false;
    DateTime? lastTime;

    if (now.isBefore(fajr)) {
      nextName = 'الفجر';
      nextTime = fajr;
      lastPrayerName = 'العشاء';
      lastPrayerKey = 'isha';
      isLastYesterday = true;
    } else if (now.isBefore(dhuhr)) {
      nextName = 'الظهر';
      nextTime = dhuhr;
      lastPrayerName = 'الفجر';
      lastPrayerKey = 'fajr';
      lastTime = fajr;
    } else if (now.isBefore(asr)) {
      nextName = 'العصر';
      nextTime = asr;
      lastPrayerName = 'الظهر';
      lastPrayerKey = 'dhuhr';
      lastTime = dhuhr;
    } else if (now.isBefore(maghrib)) {
      nextName = 'المغرب';
      nextTime = maghrib;
      lastPrayerName = 'العصر';
      lastPrayerKey = 'asr';
      lastTime = asr;
    } else if (now.isBefore(isha)) {
      nextName = 'العشاء';
      nextTime = isha;
      lastPrayerName = 'المغرب';
      lastPrayerKey = 'maghrib';
      lastTime = maghrib;
    } else {
      nextName = 'الفجر';
      nextTime = fajr.add(const Duration(days: 1));
      lastPrayerName = 'العشاء';
      lastPrayerKey = 'isha';
      lastTime = isha;
    }

    final diff = nextTime.difference(now);
    final remainingStr =
        '${diff.inHours.toString().padLeft(2, '0')}:'
        '${(diff.inMinutes % 60).toString().padLeft(2, '0')}:'
        '${(diff.inSeconds % 60).toString().padLeft(2, '0')}';

    var percentage = 0.0;
    if (lastTime != null) {
      final totalDiff = nextTime.difference(lastTime).inSeconds;
      final passedDiff = now.difference(lastTime).inSeconds;
      if (totalDiff > 0) {
        percentage = passedDiff / totalDiff;
      }
    }

    final formatter = DateFormat('EEEE, d MMMM y', 'ar');
    final currentDateStr = formatter.format(now);
    final formattedNextTime = DateFormat('hh:mm a').format(nextTime);

    emit(
      state.copyWith(
        nextSalahName: nextName,
        nextSalahTime: formattedNextTime,
        currentTimeAndNextSalahTimeDifference: remainingStr,
        thePercentageBetweenCurrentTimeAndNextSalahTime: percentage.toString(),
        doYouPrayTheLastSalah: 'هل صليت $lastPrayerName؟',
        lastSalahKey: lastPrayerKey,
        isLastSalahYesterday: isLastYesterday,
        currentDate: currentDateStr,
      ),
    );

    unawaited(
      HomeWidgetService.updateNextPrayer(
        name: nextName,
        time: formattedNextTime,
        remainingTime: remainingStr,
        progress: percentage,
        targetTimeMillis: nextTime.millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> _loadDayPrayerTimes(Emitter<HomeState> emit) async {
    emit(state.copyWith(pageState: PageState.loading));
    try {
      final todayStr = DateFormat('dd-MM-yyyy').format(DateTime.now());
      final coords = await LocationService.getCoordinatesOrDefault();
      final lat = coords.latitude;
      final lng = coords.longitude;

      final result = await getDayPrayerTimesUseCase(
        GetDayPrayerTimesRequest(date: todayStr, latitude: lat, longitude: lng),
      );
      result.fold(
        (failure) {
          AppLogger.debug(
            'HomeBloc: getDayPrayerTimes failed: ${failure.message}',
          );
          emit(
            state.copyWith(
              pageState: PageState.errorWithSnackBar,
              failure: failure,
            ),
          );
        },
        (data) {
          emit(
            state.copyWith(pageState: PageState.success, dayPrayerTimes: data),
          );
          _updateTimeAndPrayer(emit);
          unawaited(
            PrayerTimingsCache.save(
              date: DateTime.now(),
              latitude: lat,
              longitude: lng,
              timings: data,
            ),
          );
          unawaited(AzanNotificationService.scheduleDailyPrayers(data));
        },
      );
    } catch (e) {
      AppLogger.debug('HomeBloc: getDayPrayerTimes exception: $e');
      emit(state.copyWith(pageState: PageState.errorWithSnackBar));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
