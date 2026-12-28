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
    if (!di.isRegistered<KhatmaService>()) {
      di.registerLazySingleton<KhatmaService>(KhatmaService.new);
    }
    if (!di.isRegistered<DailyHabitsService>()) {
      di.registerLazySingleton<DailyHabitsService>(DailyHabitsService.new);
    }
    if (!di.isRegistered<AyahNotesService>()) {
      di.registerLazySingleton<AyahNotesService>(AyahNotesService.new);
    }
    if (!di.isRegistered<OfflineAudioService>()) {
      di.registerLazySingleton<OfflineAudioService>(OfflineAudioService.new);
    }
    if (!di.isRegistered<PrayerSettingsService>()) {
      di.registerLazySingleton<PrayerSettingsService>(
        PrayerSettingsService.new,
      );
    }
    if (!di.isRegistered<PrayerExtrasService>()) {
      di.registerLazySingleton<PrayerExtrasService>(PrayerExtrasService.new);
    }
    if (!di.isRegistered<FastingService>()) {
      di.registerLazySingleton<FastingService>(FastingService.new);
    }
    if (!di.isRegistered<SeasonalToolsService>()) {
      di.registerLazySingleton<SeasonalToolsService>(SeasonalToolsService.new);
    }
    if (!di.isRegistered<KidsCornerService>()) {
      di.registerLazySingleton<KidsCornerService>(KidsCornerService.new);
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
