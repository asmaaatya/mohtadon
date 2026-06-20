import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services_locator.dart';
import 'package:mohtadon/features/splash/splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ServicesLocator().init();
  await EssamConfig.init(
    baseUrl: 'https://twafok.com/api/',
    enableNotifications: false,
    successColor: HexColor('#00A124'),
    lightScaffoldBackgroundColor: HexColor('#FBFBFB'),
    errorColor: HexColor('#FD5A5A'),
    primaryColor: HexColor('#178a9f'),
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
            create: (context) =>
                AppThemeCubit(CacheHelper.get(key: 'isDark') ?? false),
          ),
        ],
        child: BlocBuilder<AppThemeCubit, AppThemeState>(
          builder: (context, state) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightMode(
                  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                    backgroundColor: Colors.transparent,
                  ),
                ),
                darkTheme: AppTheme.darkMode(),
                themeMode: state.isDark ? ThemeMode.dark : ThemeMode.light,
                home: SplashScreen(),
              ),
            );
          },
        ),
      ),
    );
  }
}
