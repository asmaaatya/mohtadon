// GENERATED FILE - DO NOT EDIT

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../home.dart';
part 'home_state.dart';

class HomeCubit extends BaseCubit<HomeState> {
  HomeCubit(this.getHomeUseCase, this.getDayPrayerTimesUseCase)
    : super(const HomeState());

  final GetDayPrayerTimesUseCase getDayPrayerTimesUseCase;
  final GetHomeUseCase getHomeUseCase;

  Timer? _timer;

  @override
  Future<void> initState() async {
    await super.initState();
    await _initHome();
  }

  Future<void> _initHome() async {
    await loadTodayContent();
    await getDayPrayerTimesHome();
    _startTimer();
  }

  Future<void> loadTodayContent() async {
    try {
      final duaaString = await rootBundle.loadString('assets/duaa/duaa.json');
      final ayatString = await rootBundle.loadString('assets/quran/ayat.json');

      final duaaData = jsonDecode(duaaString)['data'] as List;
      final ayatData = jsonDecode(ayatString)['data'] as List;

      final random = Random();
      final randomDuaa = duaaData[random.nextInt(duaaData.length)]['text'];
      final randomAya = ayatData[random.nextInt(ayatData.length)]['text'];

      emit(state.copyWith(randomDuaa: randomDuaa, randomAya: randomAya));
      unawaited(
        HomeWidgetService.updateDailyInspiration(
          aya: randomAya.toString(),
          duaa: randomDuaa.toString(),
        ),
      );
    } catch (e) {
      // Ignore if assets missing or parsing fails for now
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTimeAndPrayer();
    });
    _updateTimeAndPrayer();
  }

  void _updateTimeAndPrayer() {
    final now = DateTime.now();
    final formatter = DateFormat('EEEE, d MMMM y', 'ar');
    final currentDateStr = formatter.format(now);

    if (state.dayPrayerTimes != null) {
      _calculateNextPrayer(now, state.dayPrayerTimes!);
    } else {
      emit(state.copyWith(currentDate: currentDateStr));
    }
  }

  void _calculateNextPrayer(
    DateTime now,
    GetDayPrayerTimesResponse prayerTimes,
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

    AppLogger.debug('TRACE: Parsed times - Fajr: \$fajr, Isha: \$isha');
    AppLogger.debug('TRACE: Current time - now: \$now');

    String nextName = '';
    DateTime? nextTime;
    String lastPrayerName = '';
    String lastPrayerKey = '';
    bool isLastYesterday = false;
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
      nextTime = fajr.add(const Duration(days: 1)); // tomorrow's fajr
      lastPrayerName = 'العشاء';
      lastPrayerKey = 'isha';
      lastTime = isha;
    }

    AppLogger.debug('TRACE: nextName determined as: $nextName');

    final diff = nextTime.difference(now);
    final remainingStr =
        "${diff.inHours.toString().padLeft(2, '0')}:${(diff.inMinutes % 60).toString().padLeft(2, '0')}:${(diff.inSeconds % 60).toString().padLeft(2, '0')}";

    double percentage = 0.0;
    if (lastTime != null) {
      final totalDiff = nextTime.difference(lastTime).inSeconds;
      final passedDiff = now.difference(lastTime).inSeconds;
      if (totalDiff > 0) {
        percentage = passedDiff / totalDiff;
      }
    }

    final formatter = DateFormat('EEEE, d MMMM y', 'ar');
    final currentDateStr = formatter.format(now);

    AppLogger.debug('TRACE: About to emit state with nextSalahName: $nextName');

    emit(
      state.copyWith(
        nextSalahName: nextName,
        nextSalahTime: DateFormat('hh:mm a').format(nextTime),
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
        time: DateFormat('hh:mm a').format(nextTime),
        remainingTime: remainingStr,
        progress: percentage,
        targetTimeMillis: nextTime.millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> getDayPrayerTimesHome() async {
    emit(state.copyWith(pageState: PageState.loading));
    try {
      final todayStr = DateFormat('dd-MM-yyyy').format(DateTime.now());

      // Get current location, fallback to cached or Mecca coordinates
      final coords = await LocationService.getCoordinatesOrDefault();
      final lat = coords.latitude;
      final lng = coords.longitude;

      final result = await getDayPrayerTimesUseCase(
        GetDayPrayerTimesRequest(date: todayStr, latitude: lat, longitude: lng),
      );
      result.fold(
        (failure) {
          AppLogger.debug(
            'TRACE: getDayPrayerTimesHome FAILED: \${failure.message}',
          );
          emit(
            state.copyWith(
              pageState: PageState.errorWithSnackBar,
              failure: failure,
            ),
          );
        },
        (data) {
          AppLogger.debug(
            'TRACE: getDayPrayerTimesHome SUCCESS. Fajr: ${data.fajr}, Isha: ${data.isha}',
          );
          emit(
            state.copyWith(pageState: PageState.success, dayPrayerTimes: data),
          );
          _updateTimeAndPrayer();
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
      AppLogger.debug('TRACE: getDayPrayerTimesHome EXCEPTION: \$e\\n\$st');
      emit(state.copyWith(pageState: PageState.errorWithSnackBar));
    }
  }

  Future<void> getHome() async {
    // Keep it just in case something uses it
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
        (data) => emit(state.copyWith(pageState: PageState.success)),
      );
    } catch (_) {
      emit(state.copyWith(pageState: PageState.errorWithSnackBar));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
