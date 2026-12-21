// GENERATED FILE - DO NOT EDIT

import '../../home.dart';

abstract class BaseHomeRemoteDataSource {
  Future<Result<GetHomeResponse>> getHome(GetHomeRequest params);
  Future<Result<GetDayPrayerTimesResponse>> getDayPrayerTimes(
    GetDayPrayerTimesRequest params,
  );
}

class HomeRemoteDataSource implements BaseHomeRemoteDataSource {
  @override
  Future<Result<GetHomeResponse>> getHome(GetHomeRequest params) async {
    return await DioHelper.getData(
      endPoint: 'TODO_ADD_ENDPOINT',
      query: params.toJson(),
      fromJson: (data) {
        return GetHomeResponse.fromJson(data);
      },
    );
  }

  @override
  Future<Result<GetDayPrayerTimesResponse>> getDayPrayerTimes(
    GetDayPrayerTimesRequest params,
  ) async {
    return await DioHelper.getData(
      endPoint: 'https://api.aladhan.com/v1/timings/${params.date}',
      query: params.toJson(),
      fromJson: (data) {
        return GetDayPrayerTimesResponse.fromJson(data);
      },
    );
  }
}
