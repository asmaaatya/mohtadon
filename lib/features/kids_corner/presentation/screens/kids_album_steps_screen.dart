import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/kids_corner/data/kids_content_data.dart';

class KidsAlbumStepsScreen extends StatelessWidget {
  const KidsAlbumStepsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = di<KidsCornerService>();

    return DefaultTabController(
      length: 2,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF3FAFB),
          appBar: AppBar(
            title: const Text('خطواتي وألبومي 🌈'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'خطوات صغيرة اليوم'),
                Tab(text: 'ألبوم السماء والحديقة'),
              ],
            ),
          ),
          body: ValueListenableBuilder<KidsCornerState>(
            valueListenable: service.state,
            builder: (context, state, _) {
              return TabBarView(
                children: [
                  // Tab 1: Gentle Daily Small Steps (Zero Guilt)
                  ListView.separated(
                    padding: EdgeInsets.all(18.w),
                    itemCount: KidsContentData.dailySmallSteps.length,
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      final step = KidsContentData.dailySmallSteps[index];
                      final done = state.todayCompletedSteps.contains(step.id);

                      return InkWell(
                        onTap: () async {
                          unawaited(HapticFeedback.lightImpact());
                          await service.toggleSmallStep(
                            stepId: step.id,
                            parentHighlightText: step.parentHighlightText,
                          );
                          if (!context.mounted || done) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColorManager.success,
                              content: Text(
                                'برافو يا ${state.childName}! خطوة جميلة ونجمة جديدة ⭐',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(18.r),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: done
                                ? AppColorManager.success.withOpacity(0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(
                              color: done
                                  ? AppColorManager.success
                                  : AppColorManager.primary.withOpacity(0.2),
                              width: done ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                step.emoji,
                                style: TextStyle(fontSize: 32.sp),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      step.title,
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColorManager.deepTealText,
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    Text(
                                      step.subtitle,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                done
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: done
                                    ? Colors.amber.shade600
                                    : Colors.grey.shade400,
                                size: 32.sp,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Tab 2: Sky & Garden Sticker Album
                  SingleChildScrollView(
                    padding: EdgeInsets.all(18.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF148BA1), Color(0xFF2EC4B6)],
                            ),
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Text(
                            'لديك ${state.stars} نجمة ⭐ — كل ما تجمع نجوم أكتر، تتلون ملصقات ألبوم السماء والحديقة!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                                childAspectRatio: 0.9,
                              ),
                          itemCount: KidsContentData.albumStickers.length,
                          itemBuilder: (context, index) {
                            final sticker =
                                KidsContentData.albumStickers[index];
                            final unlocked =
                                state.stars >= sticker.requiredStars;

                            return Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? Colors.white
                                    : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: unlocked
                                      ? Colors.amber.shade400
                                      : Colors.grey.shade300,
                                  width: unlocked ? 1.8 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Opacity(
                                    opacity: unlocked ? 1.0 : 0.28,
                                    child: Text(
                                      sticker.emoji,
                                      style: TextStyle(fontSize: 34.sp),
                                    ),
                                  ),
                                  SizedBox(height: 6.h),
                                  Text(
                                    sticker.title,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                      color: unlocked
                                          ? AppColorManager.deepTealText
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  Text(
                                    unlocked
                                        ? 'مفتوح ✓'
                                        : '${sticker.requiredStars} ⭐',
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: unlocked
                                          ? AppColorManager.success
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
