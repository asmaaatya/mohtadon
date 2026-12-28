import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/fasting_service.dart';
import 'package:mohtadon/core/services/khatma_service.dart';
import 'package:mohtadon/core/services/seasonal_tools_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/azkar/azkar.dart';
import 'package:mohtadon/features/fasting/fasting.dart';
import 'package:mohtadon/features/home/domain/use_cases/get_day_prayer_times_use_case.dart';
import 'package:mohtadon/features/quran/quran.dart';

class TodaySmartHubCard extends StatelessWidget {
  const TodaySmartHubCard({
    super.key,
    this.onOpenPrayerTracker,
    this.dayPrayerTimes,
  });

  final VoidCallback? onOpenPrayerTracker;
  final GetDayPrayerTimesResponse? dayPrayerTimes;

  Future<void> _openSlotAzkar(BuildContext context, AzkarSlot slot) async {
    final habits = di<DailyHabitsService>();
    final category = await habits.loadCategoryForSlot(slot);
    if (!context.mounted) return;
    if (category == null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const AzkarListScreen()));
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AzkarDetailsScreen(
          category: category,
          contextSlot: slot,
          customTitle: DailyHabitsService.slotTitle(slot),
        ),
      ),
    );
  }

  IconData _slotIcon(AzkarSlot slot) {
    return switch (slot) {
      AzkarSlot.morning => Icons.wb_sunny_rounded,
      AzkarSlot.evening => Icons.wb_twilight_rounded,
      AzkarSlot.sleep => Icons.bedtime_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final habits = di<DailyHabitsService>();
    final khatma = di<KhatmaService>();
    final primary = Theme.of(context).primaryColor;
    final now = DateTime.now();
    final activeSlot = DailyHabitsService.currentSlot(now);
    final isFriday = now.weekday == DateTime.friday;

    return ValueListenableBuilder<DailyHabitsState>(
      valueListenable: habits.state,
      builder: (context, habitsState, _) {
        final slotDone = habitsState.isSlotDone(activeSlot);
        final slotProg = habitsState.slotProgress(activeSlot);
        final slotTitle = DailyHabitsService.slotTitle(activeSlot);
        final slotSubtitle = DailyHabitsService.slotSubtitle(activeSlot);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. 3-Pillar Daily Status Strip (Prayers • Wird • Azkar)
            ValueListenableBuilder<KhatmaPlanModel>(
              valueListenable: khatma.plan,
              builder: (context, plan, _) {
                return Row(
                  children: [
                    Expanded(
                      child: _PillarChip(
                        icon: Icons.mosque_rounded,
                        label: 'الصلوات',
                        value: '${habitsState.todayPrayersDone}/5',
                        done: habitsState.todayPrayersDone >= 5,
                        color: primary,
                        onTap: onOpenPrayerTracker,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _PillarChip(
                        icon: Icons.auto_stories_rounded,
                        label: 'الورد',
                        value: plan.isActive
                            ? '${plan.todayReadCount}/${plan.dailyPagesTarget}'
                            : 'ابدأ',
                        done: plan.isActive && plan.isTodayWirdCompleted,
                        color: AppColorManager.moshafAccent,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => plan.isActive
                                  ? QuranMushafScreen(
                                      initialPage: plan.estimatedMushafPage,
                                      isWirdMode: true,
                                      wirdType: plan.type,
                                    )
                                  : const KhatmaScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: _PillarChip(
                        icon: _slotIcon(activeSlot),
                        label: 'الأذكار',
                        value: '${habitsState.completedAzkarSlotsCount}/3',
                        done: slotDone,
                        color: AppColorManager.hadithAccent,
                        onTap: () => _openSlotAzkar(context, activeSlot),
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 14.h),

            // 1a. Active Fasting Today Banner (only shown when user marked Fasting Today)
            if (di.isRegistered<FastingService>())
              ValueListenableBuilder<FastingState>(
                valueListenable: di<FastingService>().state,
                builder: (context, fastingState, _) {
                  if (!fastingState.isFastingToday) {
                    return const SizedBox.shrink();
                  }
                  final type = fastingState.todayFastingType;
                  String iftarInfo = 'تقبّل الله صيامك';
                  if (dayPrayerTimes != null &&
                      dayPrayerTimes!.maghrib.isNotEmpty) {
                    final maghrib = AppConstants.parsePrayerTime(
                      dayPrayerTimes!.maghrib,
                      now,
                    );
                    if (maghrib != null) {
                      final cleanMaghrib = AppConstants.cleanPrayerTime(
                        dayPrayerTimes!.maghrib,
                      );
                      if (maghrib.isAfter(now)) {
                        final diff = maghrib.difference(now);
                        iftarInfo =
                            'متبقي على الإفطار ($cleanMaghrib): ${diff.inHours} س ${diff.inMinutes % 60} د';
                      } else {
                        iftarInfo =
                            'حان وقت الإفطار ($cleanMaghrib) — تقبّل الله';
                      }
                    }
                  }
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FastingScreen(
                              todayMaghribRaw: dayPrayerTimes?.maghrib,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorManager.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: AppColorManager.success.withOpacity(0.45),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                color: AppColorManager.success.withOpacity(
                                  0.16,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.nights_stay_rounded,
                                color: AppColorManager.success,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'صائم اليوم (${type != null ? FastingService.typeLabel(type) : 'تطوع'}) 🌙',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColorManager.success,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    iftarInfo,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'نسخ دعاء الإفطار',
                              icon: Icon(
                                Icons.copy_rounded,
                                size: 18.sp,
                                color: AppColorManager.success,
                              ),
                              onPressed: () async {
                                await Clipboard.setData(
                                  const ClipboardData(
                                    text: FastingService.iftarDuaa,
                                  ),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ دعاء الإفطار'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

            // 1b. Opt-in Ramadan / Last 10 Nights & Sunnah Fasting Banners
            ValueListenableBuilder<SeasonalToolsState>(
              valueListenable: di<SeasonalToolsService>().state,
              builder: (context, seasonalState, _) {
                final seasonalService = di<SeasonalToolsService>();
                final fastingLabel = seasonalService.todayFastingLabel(now);
                final showRamadan = seasonalState.ramadanModeEnabled;
                if (!showRamadan && fastingLabel == null) {
                  return const SizedBox.shrink();
                }

                final inRamadan = SeasonalToolsService.isRamadan(now);
                final lastTen = SeasonalToolsService.isLastTenNights(now);
                final daysLeft = SeasonalToolsService.daysUntilRamadan(now);
                final hijriNow = HijriCalendar.fromDate(now);
                final suhoor = dayPrayerTimes != null
                    ? AppConstants.cleanPrayerTime(dayPrayerTimes!.fajr)
                    : '--:--';
                final iftar = dayPrayerTimes != null
                    ? AppConstants.cleanPrayerTime(dayPrayerTimes!.maghrib)
                    : '--:--';

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showRamadan) ...[
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF134E5E), Color(0xFF148BA1)],
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                          ),
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.nights_stay_rounded,
                                  color: Colors.amber.shade200,
                                  size: 22.sp,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    lastTen
                                        ? 'العشر الأواخر من رمضان • اليوم ${hijriNow.hDay}'
                                        : (inRamadan
                                              ? 'رمضان كريم • اليوم ${hijriNow.hDay} من 30'
                                              : 'وضع رمضان • متبقي $daysLeft يوماً'),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            Row(
                              children: [
                                Expanded(
                                  child: _RamadanTimePill(
                                    label: 'الإمساك / الفجر',
                                    time: suhoor,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: _RamadanTimePill(
                                    label: 'الإفطار / المغرب',
                                    time: iftar,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            InkWell(
                              onTap: () async {
                                await Clipboard.setData(
                                  const ClipboardData(
                                    text: SeasonalToolsService.laylatAlQadrDuaa,
                                  ),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ دعاء ليلة القدر'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(10.r),
                              child: Container(
                                padding: EdgeInsets.all(10.w),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Text(
                                  'دعاء ليلة القدر: «${SeasonalToolsService.laylatAlQadrDuaa}»',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.amiri(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                    ],
                    if (fastingLabel != null) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorManager.duaaAccent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: AppColorManager.duaaAccent.withOpacity(0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.nights_stay_outlined,
                              color: AppColorManager.duaaAccent,
                              size: 18.sp,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                fastingLabel,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                    ],
                  ],
                );
              },
            ),

            // 2. Friday Special Card (Surah Al-Kahf + Salawat Counter)
            if (isFriday) ...[
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColorManager.hadithAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(
                    color: AppColorManager.hadithAccent.withOpacity(0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: AppColorManager.hadithAccent,
                          size: 22.sp,
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'جمعة مباركة • نور ما بين الجمعتين',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColorManager.hadithAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              unawaited(habits.markFridayKahfDone());
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const QuranMushafScreen(initialPage: 293),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: habitsState.fridayKahfDone
                                  ? AppColorManager.success
                                  : AppColorManager.hadithAccent,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 10.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            icon: Icon(
                              habitsState.fridayKahfDone
                                  ? Icons.check_circle_rounded
                                  : Icons.menu_book_rounded,
                              size: 18.sp,
                            ),
                            label: Text(
                              habitsState.fridayKahfDone
                                  ? 'سورة الكهف ✓'
                                  : 'سورة الكهف (ص 293)',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        OutlinedButton.icon(
                          onPressed: habits.incrementFridaySalawat,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColorManager.hadithAccent,
                            side: BorderSide(
                              color: AppColorManager.hadithAccent.withOpacity(
                                0.5,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 10.h,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          icon: Icon(Icons.favorite_rounded, size: 16.sp),
                          label: Text(
                            'ﷺ ${habitsState.fridaySalawatCount}',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 14.h),
            ],

            // 3. Context-Aware Azkar Card (calms/collapses automatically once completed!)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: slotDone
                  ? InkWell(
                      key: ValueKey('done_$activeSlot'),
                      onTap: () => _openSlotAzkar(context, activeSlot),
                      borderRadius: BorderRadius.circular(14.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorManager.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: AppColorManager.success.withOpacity(0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: AppColorManager.success,
                              size: 20.sp,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                'أتممت $slotTitle بحمد الله — تم تهدئة التنبيه اليوم',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColorManager.success,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13.sp,
                              color: AppColorManager.success,
                            ),
                          ],
                        ),
                      ),
                    )
                  : InkWell(
                      key: ValueKey('active_$activeSlot'),
                      onTap: () => _openSlotAzkar(context, activeSlot),
                      borderRadius: BorderRadius.circular(18.r),
                      child: Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: primary.withOpacity(0.22)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 10.r,
                              offset: Offset(0, 4.h),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color: primary.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Icon(
                                    _slotIcon(activeSlot),
                                    color: primary,
                                    size: 22.sp,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        slotTitle,
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        slotSubtitle,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Text(
                                    slotProg > 0 ? 'أكمل' : 'ابدأ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (slotProg > 0) ...[
                              SizedBox(height: 10.h),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6.r),
                                child: LinearProgressIndicator(
                                  value: slotProg,
                                  minHeight: 5.h,
                                  backgroundColor: primary.withOpacity(0.14),
                                  color: primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PillarChip extends StatelessWidget {
  const _PillarChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.done,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool done;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = done ? AppColorManager.success : color;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: done
              ? AppColorManager.success.withOpacity(0.1)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: activeColor.withOpacity(0.28)),
        ),
        child: Column(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : icon,
              color: activeColor,
              size: 18.sp,
            ),
            SizedBox(height: 4.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: activeColor,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _RamadanTimePill extends StatelessWidget {
  const _RamadanTimePill({required this.label, required this.time});

  final String label;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 11.sp,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            time,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
