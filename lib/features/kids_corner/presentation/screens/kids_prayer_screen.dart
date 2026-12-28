import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/kids_corner/data/kids_content_data.dart';
import 'package:mohtadon/features/kids_corner/presentation/screens/kids_games_screen.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_celebration_widget.dart';

class KidsPrayerScreen extends StatelessWidget {
  const KidsPrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = di<KidsCornerService>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: AppColorManager.primary,
          title: const Text('صلواتي اليوم 🕌'),
        ),
        body: ValueListenableBuilder<KidsCornerState>(
          valueListenable: service.state,
          builder: (context, state, _) {
            final doneCount = state.todayCompletedPrayers.length;
            final allFiveDone = doneCount >= 5;

            return SingleChildScrollView(
              padding: EdgeInsets.all(18.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Cheerful 5-Stars Prayer Banner
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: allFiveDone
                            ? [
                                AppColorManager.success,
                                AppColorManager.primaryLight,
                              ]
                            : [
                                AppColorManager.primary,
                                AppColorManager.primaryLight,
                              ],
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                      ),
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColorManager.primary.withOpacity(0.24),
                          blurRadius: 16.r,
                          offset: Offset(0, 6.h),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          allFiveDone
                              ? 'ما شاء الله يا ${state.childName}! أتممت صلوات اليوم 🌟'
                              : 'كل صلاة تضيء نجمة جديدة يا ${state.childName}!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 14.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (i) {
                            final lit = i < doneCount;
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 5.w),
                              child: AnimatedScale(
                                scale: lit ? 1.15 : 0.92,
                                duration: const Duration(milliseconds: 220),
                                child: Icon(
                                  lit
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: lit
                                      ? Colors.amber.shade300
                                      : Colors.white.withOpacity(0.55),
                                  size: 34.sp,
                                ),
                              ),
                            );
                          }),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          'صليت $doneCount من 5 صلوات اليوم',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.95),
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // 5 Cheerful Prayer Cards
                  ...KidsContentData.kidsPrayers.map((prayer) {
                    final done = state.todayCompletedPrayers.contains(
                      prayer.key,
                    );
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: InkWell(
                        onTap: () async {
                          unawaited(HapticFeedback.lightImpact());
                          final markedDone = await service.toggleKidsPrayer(
                            prayerKey: prayer.key,
                            prayerArabicName: prayer.name,
                          );
                          if (!context.mounted || !markedDone) return;
                          final updatedCount =
                              service.state.value.todayCompletedPrayers.length;
                          final finishedAll = updatedCount >= 5;
                          unawaited(
                            KidsCelebrationDialog.show(
                              context,
                              style: finishedAll
                                  ? KidsCelebrationStyle.trophy
                                  : KidsCelebrationStyle.starBurst,
                              title: finishedAll
                                  ? 'بطل الصلاة يا ${state.childName}! 🏆'
                                  : 'برافو يا ${state.childName}!',
                              subtitle: finishedAll
                                  ? 'أتممت الصلوات الخمس اليوم وحصلت على نجمتين ⭐⭐'
                                  : 'تقبّل الله صلاة ${prayer.name} وحصلت على نجمة ⭐',
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(20.r),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: done
                                ? AppColorManager.success.withOpacity(0.10)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: done
                                  ? AppColorManager.success
                                  : prayer.accentColor.withOpacity(0.32),
                              width: done ? 2 : 1.3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: prayer.accentColor.withOpacity(0.08),
                                blurRadius: 10.r,
                                offset: Offset(0, 4.h),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 56.w,
                                height: 56.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: prayer.accentColor.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Text(
                                  prayer.emoji,
                                  style: TextStyle(fontSize: 30.sp),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'صلاة ${prayer.name}',
                                          style: TextStyle(
                                            fontSize: 17.sp,
                                            fontWeight: FontWeight.bold,
                                            color: AppColorManager.deepTealText,
                                          ),
                                        ),
                                        SizedBox(width: 8.w),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                            vertical: 2.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: prayer.accentColor
                                                .withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(
                                              10.r,
                                            ),
                                          ),
                                          child: Text(
                                            prayer.rakaatLabel,
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.bold,
                                              color: prayer.accentColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      prayer.subtitle,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: done
                                      ? AppColorManager.success
                                      : prayer.accentColor.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  done
                                      ? Icons.star_rounded
                                      : Icons.check_rounded,
                                  color: done
                                      ? Colors.white
                                      : prayer.accentColor,
                                  size: 22.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  SizedBox(height: 10.h),

                  // Gentle Wudu Reminder Card linking to Wudu Game
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const KidsGamesScreen(),
                      ),
                    ),
                    borderRadius: BorderRadius.circular(18.r),
                    child: Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: AppColorManager.primary.withOpacity(0.24),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text('💧', style: TextStyle(fontSize: 28.sp)),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'تفتكر خطوات الوضوء قبل الصلاة؟',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColorManager.deepTealText,
                                  ),
                                ),
                                Text(
                                  'جرّب لعبة ترتيب خطوات الوضوء وخد نجمتين!',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_left_rounded,
                            color: AppColorManager.primary,
                            size: 24.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
