// GENERATED FILE - DO NOT EDIT

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:mohtadon/features/Home/home_di.dart';
import 'package:mohtadon/features/splash/splash_di.dart';

final di = GetIt.instance;

class ServicesLocator {
  void init() {
    debugPrint('Initializing ServicesLocator...');

    // Core Services
    SplashDI();
    HomeDI();
    debugPrint('ServicesLocator initialized successfully!');
  }
}
