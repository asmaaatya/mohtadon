import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mohtadon/core/core.dart';
import 'package:mohtadon/features/splash/splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  await initializeDateFormatting('ar', null);
  ServicesLocator().init();
  await di<KhatmaService>().init();
  await di<DailyHabitsService>().init();
  await di<AyahNotesService>().init();
  await di<OfflineAudioService>().init();
  await di<PrayerSettingsService>().init();
  await di<PrayerExtrasService>().init();
  await di<FastingService>().init();
  await di<SeasonalToolsService>().init();
  await di<KidsCornerService>().init();
  await HomeWidgetService.init();
  await AzanNotificationService.init();
  await EssamConfig.init(
    baseUrl: '',
    enableNotifications: false,
    successColor: AppColorManager.success,
    lightScaffoldBackgroundColor: AppColorManager.lightBackground,
    errorColor: AppColorManager.error,
    primaryColor: AppColorManager.primary,
    notificationIcon: '@mipmap/ic_launcher',
  );
  FlutterNativeSplash.remove();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      useInheritedMediaQuery: true,
      ensureScreenSize: false,
      designSize: const Size(375, 812),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => ThemeBloc(
              initialIsDark: (CacheHelper.get(key: 'isDark') as bool?) ?? false,
            ),
          ),
        ],
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, state) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: MohtadonTheme.light(),
                darkTheme: MohtadonTheme.dark(),
                themeMode: state.isDark ? ThemeMode.dark : ThemeMode.light,
                home: const SplashScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}
