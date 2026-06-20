// GENERATED FILE - DO NOT EDIT

import 'package:get_it/get_it.dart';

import 'splash.dart';

final di = GetIt.instance;

class SplashDI {
  SplashDI() {
    call();
  }

  void call() {
    di
      ..registerLazySingleton<BaseSplashRemoteDataSource>(
        () => SplashRemoteDataSource(),
      )
      ..registerLazySingleton<BaseSplashRepository>(
        () => SplashRepository(di()),
      )
      ..registerLazySingleton(() => GetSplashUseCase(di()))
      ..registerFactory(() => SplashCubit(di()));
  }
}
