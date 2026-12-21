import 'package:flutter/material.dart';
import 'package:mohtadon/features/home/home.dart';
import 'package:mohtadon/features/more/more.dart';
import 'package:mohtadon/features/prayer_tracker/prayer_tracker.dart';
import 'package:mohtadon/features/quran/quran.dart';
import 'package:mohtadon/features/radio/radio.dart';
import 'package:mohtadon/features/reciters/reciters.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 2});

  /// Default tab index is 2 (الرئيسية - Home) matching the Android navigation.
  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final screens = <Widget>[
      const PrayerTrackerScreen(),
      QuranOptionsScreen(
        onOpenReciters: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const RecitersScreen()),
          );
        },
      ),
      HomeScreen(onSwitchTab: _switchTab),
      const RadioScreen(),
      const MoreScreen(),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: screens),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MiniAudioPlayer(
              onTapPlayer: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AudioPlayerScreen(),
                  ),
                );
              },
            ),
            NavigationBar(
              selectedIndex: _currentIndex,
              indicatorColor: primary.withOpacity(0.16),
              onDestinationSelected: _switchTab,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.fact_check_outlined),
                  selectedIcon: Icon(Icons.fact_check_rounded, color: primary),
                  label: 'الصلوات',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded, color: primary),
                  label: 'القرآن',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded, color: primary),
                  label: 'الرئيسية',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.radio_outlined),
                  selectedIcon: Icon(Icons.radio_rounded, color: primary),
                  label: 'الراديو',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded, color: primary),
                  label: 'المزيد',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
