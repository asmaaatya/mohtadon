// GENERATED FILE - DO NOT EDIT

part of 'home_cubit.dart';

class HomeState extends BaseState {
  const HomeState({
    super.pageState = PageState.init,
    super.failure,
    super.successMessage,
    super.successIcon,
    this.dayPrayerTimes,
    this.nextSalahName = '',
    this.nextSalahTime = '',
    this.currentTimeAndNextSalahTimeDifference = '',
    this.doYouPrayTheLastSalah = '',
    this.thePercentageBetweenCurrentTimeAndNextSalahTime = '',
    this.currentDate = '',
    this.randomAya = '',
    this.randomDuaa = '',
  });

  final GetDayPrayerTimesResponse? dayPrayerTimes;
  final String nextSalahName;
  final String nextSalahTime;
  final String currentTimeAndNextSalahTimeDifference;
  final String doYouPrayTheLastSalah;
  final String thePercentageBetweenCurrentTimeAndNextSalahTime;
  final String currentDate;
  final String randomAya;
  final String randomDuaa;

  @override
  HomeState copyWith({
    PageState? pageState,
    Failure? failure,
    String? successMessage,
    String? successIcon,
    GetDayPrayerTimesResponse? dayPrayerTimes,
    String? nextSalahName,
    String? nextSalahTime,
    String? currentTimeAndNextSalahTimeDifference,
    String? doYouPrayTheLastSalah,
    String? thePercentageBetweenCurrentTimeAndNextSalahTime,
    String? currentDate,
    String? randomAya,
    String? randomDuaa,
  }) {
    return HomeState(
      pageState: pageState ?? this.pageState,
      failure: failure ?? this.failure,
      successMessage: successMessage ?? this.successMessage,
      successIcon: successIcon ?? this.successIcon,
      dayPrayerTimes: dayPrayerTimes ?? this.dayPrayerTimes,
      nextSalahName: nextSalahName ?? this.nextSalahName,
      nextSalahTime: nextSalahTime ?? this.nextSalahTime,
      currentTimeAndNextSalahTimeDifference:
          currentTimeAndNextSalahTimeDifference ??
              this.currentTimeAndNextSalahTimeDifference,
      doYouPrayTheLastSalah:
          doYouPrayTheLastSalah ?? this.doYouPrayTheLastSalah,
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
        dayPrayerTimes,
        nextSalahName,
        nextSalahTime,
        currentTimeAndNextSalahTimeDifference,
        doYouPrayTheLastSalah,
        thePercentageBetweenCurrentTimeAndNextSalahTime,
        currentDate,
        randomAya,
        randomDuaa,
      
      ];
}
