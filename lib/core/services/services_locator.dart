import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:mohtadon/features/home/home.dart';
import 'package:mohtadon/features/home/home_di.dart';
import 'package:mohtadon/features/splash/splash.dart';
import 'package:mohtadon/features/splash/splash_di.dart';

final di = GetIt.instance;

class ServicesLocator {
  void init() {
    debugPrint('Initializing ServicesLocator...');

    if (!di.isRegistered<AudioPlayerService>()) {
      di.registerLazySingleton<AudioPlayerService>(AudioPlayerService.new);
    }
    if (!di.isRegistered<QuranDatabaseService>()) {
      di.registerLazySingleton<QuranDatabaseService>(QuranDatabaseService.new);
    }

    // Feature DI
    if (!di.isRegistered<BaseSplashRemoteDataSource>()) {
      SplashDI();
    }
    if (!di.isRegistered<BaseHomeRemoteDataSource>()) {
      HomeDI();
    }
    debugPrint('ServicesLocator initialized successfully!');
  }
}
