import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/core/bloc/theme_bloc.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/features/main_shell/main_shell.dart';

import '../../splash.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider<SplashBloc>(
      create: (_) => di<SplashBloc>(),
      child: Scaffold(
        body: _SplashTimer(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  isDark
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
                    context.read<ThemeBloc>().add(const ThemeToggled());
                  },
                  child: Image.asset('assets/png/logo.png', width: 250),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
