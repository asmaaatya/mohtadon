// GENERATED FILE - DO NOT EDIT

import 'package:get_it/get_it.dart';

import 'home.dart';

final di = GetIt.instance;

class HomeDI {
  HomeDI() {
    call();
  }

  void call() {
    di
      ..registerLazySingleton<BaseHomeRemoteDataSource>(
        HomeRemoteDataSource.new,
      )
      ..registerLazySingleton<BaseHomeRepository>(() => HomeRepository(di()))
      ..registerLazySingleton(() => GetHomeUseCase(di()))
      ..registerLazySingleton(() => GetDayPrayerTimesUseCase(di()))
      ..registerFactory(() => HomeCubit(di(), di()));
  }
}
