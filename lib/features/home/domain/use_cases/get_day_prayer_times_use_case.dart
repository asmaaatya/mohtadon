// GENERATED FILE - DO NOT EDIT

import 'package:equatable/equatable.dart';
import '../../home.dart';

class GetDayPrayerTimesUseCase
    extends BaseUseCase<GetDayPrayerTimesResponse, GetDayPrayerTimesRequest> {
  GetDayPrayerTimesUseCase(this.repository);
  final BaseHomeRepository repository;

  @override
  Future<Result<GetDayPrayerTimesResponse>> call(
    GetDayPrayerTimesRequest params,
  ) async {
    return await repository.getDayPrayerTimes(params);
  }
}

class GetDayPrayerTimesRequest extends Equatable {
  const GetDayPrayerTimesRequest({
    required this.date,
    required this.latitude,
    required this.longitude,
  });

  final String date;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  List<Object?> get props => [date, latitude, longitude];
}

class GetDayPrayerTimesResponse extends Equatable {
  const GetDayPrayerTimesResponse({
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  factory GetDayPrayerTimesResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> timings = {};
    final rawTimings =
        (json['data'] is Map ? json['data']['timings'] : null) ??
        json['timings'];

    if (rawTimings is Map) {
      timings = Map<String, dynamic>.from(rawTimings);
    }

    return GetDayPrayerTimesResponse(
      fajr: timings['Fajr']?.toString() ?? '',
      dhuhr: timings['Dhuhr']?.toString() ?? '',
      asr: timings['Asr']?.toString() ?? '',
      maghrib: timings['Maghrib']?.toString() ?? '',
      isha: timings['Isha']?.toString() ?? '',
    );
  }

  final String fajr;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;

  Map<String, dynamic> toJson() => {
    'fajr': fajr,
    'dhuhr': dhuhr,
    'asr': asr,
    'maghrib': maghrib,
    'isha': isha,
  };

  @override
  List<Object?> get props => [fajr, dhuhr, asr, maghrib, isha];
}
