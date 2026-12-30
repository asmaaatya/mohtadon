import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/features/azkar/azkar.dart';
import 'package:mohtadon/features/duaa/duaa.dart';
import 'package:mohtadon/features/fasting/fasting.dart';
import 'package:mohtadon/features/hadith/hadith.dart';
import 'package:mohtadon/features/home/presentation/widgets/today_smart_hub_card.dart';
import 'package:mohtadon/features/kids_corner/kids_corner.dart';
import 'package:mohtadon/features/more/more.dart';
import 'package:mohtadon/features/prayer_tracker/prayer_tracker.dart';
import 'package:mohtadon/features/qibla/qibla.dart';
import 'package:mohtadon/features/quran/quran.dart';
import 'package:mohtadon/features/tafseer/tafseer.dart';

import '../../home.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onSwitchTab});

  final ValueChanged<int>? onSwitchTab;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeBloc>(
      create: (_) => di<HomeBloc>()..add(const HomeStarted()),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: SafeArea(
            child: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Header (Greeting & Date)
                      _buildHeader(context, state),
                      SizedBox(height: 16.h),

                      // 1b. Travel Mode City-Change Banner (only appears when moved >= 20 km)
                      ValueListenableBuilder<PrayerSettingsState>(
                        valueListenable: di<PrayerSettingsService>().state,
                        builder: (context, settings, _) {
                          final notice = settings.travelNotice;
                          if (notice == null || notice.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Container(
                            margin: EdgeInsets.only(bottom: 14.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 10.h,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.flight_takeoff_rounded,
                                  color: Theme.of(context).primaryColor,
                                  size: 20.sp,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    notice,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.close_rounded, size: 18.sp),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: di<PrayerSettingsService>()
                                      .clearTravelNotice,
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      // 2. Next Prayer Card (tap opens Prayer Tracker; hides "هل صليت...؟" once marked)
                      if (state.nextSalahName.isNotEmpty)
                        ValueListenableBuilder<DailyHabitsState>(
                          valueListenable: di<DailyHabitsService>().state,
                          builder: (context, habitsState, _) {
                            final lastPrayerMarked = state.isLastSalahYesterday
                                ? habitsState.yesterdayIshaPerformed
                                : habitsState.todayPerformedPrayers.contains(
                                    state.lastSalahKey,
                                  );
                            return NextPrayerCard(
                              nextSalahName: state.nextSalahName,
                              nextSalahTime: state.nextSalahTime,
                              currentTimeAndNextSalahTimeDifference:
                                  state.currentTimeAndNextSalahTimeDifference,
                              percentageBetweenCurrentTimeAndNextSalahTime: state
                                  .thePercentageBetweenCurrentTimeAndNextSalahTime,
                              doYouPrayTheLastSalah: lastPrayerMarked
                                  ? ''
                                  : state.doYouPrayTheLastSalah,
                              onTap: () {
                                if (onSwitchTab != null) {
                                  onSwitchTab!(0);
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const PrayerTrackerScreen(
                                        showBackButton: true,
                                      ),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                      SizedBox(height: 18.h),

                      // 2b. Today Smart Hub (3-Pillar Strip, Ramadan/Fasting, Friday Kahf, Contextual Azkar)
                      TodaySmartHubCard(
                        dayPrayerTimes: state.dayPrayerTimes,
                        onOpenPrayerTracker: () {
                          if (onSwitchTab != null) {
                            onSwitchTab!(0);
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PrayerTrackerScreen(
                                  showBackButton: true,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      SizedBox(height: 14.h),

                      // 2c. Daily Quran Wird / Khatma Card
                      const DailyWirdCard(),

                      // 2d. Optional Kids Corner Quick Launcher (only visible when opt-in toggle is ON)
                      ValueListenableBuilder<KidsCornerState>(
                        valueListenable: di<KidsCornerService>().state,
                        builder: (context, kidsState, _) {
                          if (!kidsState.isEnabled) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.only(top: 12.h),
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const KidsHomeScreen(),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(16.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 12.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: Theme.of(
                                      context,
                                    ).primaryColor.withOpacity(0.28),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '🌟',
                                      style: TextStyle(fontSize: 22.sp),
                                    ),
                                    SizedBox(width: 10.w),
                                    Expanded(
                                      child: Text(
                                        'ركن الأطفال • ${kidsState.childName} (${kidsState.stars} ⭐)',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).primaryColor,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 15.sp,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 24.h),

                      // 3. Navigation Grid
                      Text(
                        'الخدمات الإسلامية',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildNavigationGrid(context, state),
                      SizedBox(height: 28.h),

                      // 4. Today's Content
                      Text(
                        'إضاءات اليوم',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildTodayContent(
                        context,
                        'دعاء اليوم',
                        state.randomDuaa,
                        Icons.clean_hands,
                      ),
                      SizedBox(height: 16.h),
                      _buildTodayContent(
                        context,
                        'آية اليوم',
                        state.randomAya,
                        Icons.menu_book,
                      ),
                      SizedBox(height: 32.h),

                      // 5. Prayer Tracker Button
                      _buildTrackerButton(context),
                      SizedBox(height: 20.h),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, HomeState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'السلام عليكم ورحمة الله',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'أهلاً بك في مهتدون',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ),
        if (state.currentDate.isNotEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16.sp,
                  color: Theme.of(context).primaryColor,
                ),
                SizedBox(width: 8.w),
                Text(
                  state.currentDate,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTodayContent(
    BuildContext context,
    String title,
    String content,
    IconData icon,
  ) {
    if (content.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15.r,
            offset: Offset(0, 5.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).primaryColor,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(content, style: GoogleFonts.amiri(fontSize: 20.sp, height: 1.8)),
        ],
      ),
    );
  }

  Widget _buildNavigationGrid(BuildContext context, HomeState state) {
    final items = [
      (
        title: 'الأذكار',
        icon: Icons.book_outlined,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AzkarListScreen()),
        ),
      ),
      (
        title: 'الصيام',
        icon: Icons.nights_stay_outlined,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                FastingScreen(todayMaghribRaw: state.dayPrayerTimes?.maghrib),
          ),
        ),
      ),
      (
        title: 'الأدعية',
        icon: Icons.pan_tool_outlined,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const DuaaListScreen())),
      ),
      (
        title: 'الحديث',
        icon: Icons.menu_book_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const HadithBooksScreen()),
        ),
      ),
      (
        title: 'التفسير',
        icon: Icons.chrome_reader_mode_outlined,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const TafseerSurahListScreen(),
          ),
        ),
      ),
      (
        title: 'القبلة',
        icon: Icons.explore_outlined,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const QiblaScreen())),
      ),
      (
        title: 'المزيد',
        icon: Icons.grid_view_rounded,
        onTap: () {
          if (onSwitchTab != null) {
            onSwitchTab!(4);
          } else {
            Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const MoreScreen()));
          }
        },
      ),
    ];

    return SizedBox(
      height: 110.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        clipBehavior: Clip.none,
        separatorBuilder: (context, index) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(16.r),
            child: Container(
              width: 100.w,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.icon,
                      color: Theme.of(context).primaryColor,
                      size: 28.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrackerButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 15.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          if (onSwitchTab != null) {
            onSwitchTab!(0);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PrayerTrackerScreen(showBackButton: true),
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 22.sp),
            SizedBox(width: 10.w),
            Text(
              'متابعة الصلوات',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
