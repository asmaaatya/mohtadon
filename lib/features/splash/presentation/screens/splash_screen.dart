// GENERATED FILE - DO NOT EDIT

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/home.dart';         
import '../../splash.dart';

class SplashScreen extends BaseView<SplashCubit, SplashState> {
  SplashScreen({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Widget body(BuildContext context, SplashState state) => _SplashTimer(
    child: Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
                       context.isDarkMode
                ? 'assets/png/islamic_bg.png'
                : 'assets/png/islamic_bg_light.png',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Center(
        child: ZoomIn(
          duration: const Duration(milliseconds: 2000),
          child: GestureDetector(
            onTap: () {
              context.read<AppThemeCubit>().toggleTheme();
            },
            child: Image.asset('assets/png/logo.png', width: 250),
          ),
        ),
      ),
    ),
  );
}

class _SplashTimer extends StatefulWidget {
  const _SplashTimer({required this.child});
  final Widget child;

  @override
  State<_SplashTimer> createState() => _SplashTimerState();
}

class _SplashTimerState extends State<_SplashTimer> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => HomeScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
