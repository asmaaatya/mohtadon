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
        () => HomeRemoteDataSource(),
      )
      ..registerLazySingleton<BaseHomeRepository>(() => HomeRepository(di()))
      ..registerLazySingleton(() => GetHomeUseCase(di()))
      ..registerFactory(() => HomeCubit(di()));
  }
}
