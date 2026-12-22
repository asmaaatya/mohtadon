import 'package:flutter/material.dart';
import 'package:mohtadon/features/home/home.dart';
import 'package:mohtadon/features/more/more.dart';
import 'package:mohtadon/features/prayer_tracker/prayer_tracker.dart';
import 'package:mohtadon/features/quran/quran.dart';
import 'package:mohtadon/features/radio/radio.dart';
import 'package:mohtadon/features/reciters/reciters.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 2});

  /// Default tab index is 2 (الرئيسية - Home), docked in the center notch.
  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  static const int _homeIndex = 2;

  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark
        ? AppColorManager.primaryLight
        : AppColorManager.primary;
    final inactiveColor = isDark
        ? Colors.white60
        : AppColorManager.subtitleTealText;
    final barBg = isDark
        ? AppColorManager.darkSurface
        : AppColorManager.lightCard;
    final isHomeSelected = _currentIndex == _homeIndex;

    final screens = <Widget>[
      PrayerTrackerScreen(isActive: _currentIndex == 0),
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
        resizeToAvoidBottomInset: false,
        body: Column(
          children: [
            Expanded(
              child: IndexedStack(index: _currentIndex, children: screens),
            ),
            MiniAudioPlayer(
              extraBottomMargin: 28,
              onTapPlayer: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AudioPlayerScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: SizedBox(
          width: 58,
          height: 58,
          child: FloatingActionButton(
            heroTag: 'main_shell_home_fab',
            tooltip: 'الرئيسية',
            elevation: isHomeSelected ? 6 : 2,
            shape: CircleBorder(
              side: isHomeSelected
                  ? BorderSide.none
                  : BorderSide(
                      color: activeColor.withOpacity(0.35),
                      width: 1.5,
                    ),
            ),
            backgroundColor: isHomeSelected
                ? AppColorManager.primary
                : (isDark
                      ? AppColorManager.darkCard
                      : AppColorManager.lightCard),
            foregroundColor: isHomeSelected ? Colors.white : activeColor,
            onPressed: () => _switchTab(_homeIndex),
            child: Icon(
              isHomeSelected ? Icons.home_rounded : Icons.home_outlined,
              size: 28,
            ),
          ),
        ),
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          clipBehavior: Clip.antiAlias,
          elevation: 10,
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          color: barBg,
          surfaceTintColor: Colors.transparent,
          child: Row(
            children: [
              _NavBarTabItem(
                label: 'الصلوات',
                icon: Icons.fact_check_outlined,
                selectedIcon: Icons.fact_check_rounded,
                selected: _currentIndex == 0,
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                onTap: () => _switchTab(0),
              ),
              _NavBarTabItem(
                label: 'القرآن',
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book_rounded,
                selected: _currentIndex == 1,
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                onTap: () => _switchTab(1),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _switchTab(_homeIndex),
                child: SizedBox(
                  width: 74,
                  height: double.infinity,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Text(
                        'الرئيسية',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.2,
                          fontWeight: isHomeSelected
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: isHomeSelected ? activeColor : inactiveColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _NavBarTabItem(
                label: 'الراديو',
                icon: Icons.radio_outlined,
                selectedIcon: Icons.radio_rounded,
                selected: _currentIndex == 3,
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                onTap: () => _switchTab(3),
              ),
              _NavBarTabItem(
                label: 'المزيد',
                icon: Icons.grid_view_outlined,
                selectedIcon: Icons.grid_view_rounded,
                selected: _currentIndex == 4,
                activeColor: activeColor,
                inactiveColor: inactiveColor,
                onTap: () => _switchTab(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarTabItem extends StatelessWidget {
  const _NavBarTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? activeColor.withOpacity(isDark ? 0.22 : 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  selected ? selectedIcon : icon,
                  size: 22,
                  color: selected ? activeColor : inactiveColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
