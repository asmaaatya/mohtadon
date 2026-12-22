import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/khatma_service.dart';
import 'package:mohtadon/core/services/quran_database_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/quran/data/models/khatma_plan_model.dart';
import 'package:mohtadon/features/quran/presentation/screens/khatma_screen.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_mushaf_screen.dart';

class DailyWirdCard extends StatefulWidget {
  const DailyWirdCard({super.key});

  @override
  State<DailyWirdCard> createState() => _DailyWirdCardState();
}

class _DailyWirdCardState extends State<DailyWirdCard> {
  KhatmaType? _selectedType;

  Future<void> _openWirdInMushaf(KhatmaPlanModel plan) async {
    var page = plan.estimatedMushafPage;
    if (plan.unit == KhatmaUnit.ayat) {
      page = await di<QuranDatabaseService>().getPageForAyaId(
        plan.currentPosition,
      );
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuranMushafScreen(
          initialPage: page,
          isWirdMode: true,
          wirdType: plan.type,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = di<KhatmaService>();
    final primary = Theme.of(context).primaryColor;

    return ValueListenableBuilder<Map<KhatmaType, KhatmaPlanModel>>(
      valueListenable: service.plans,
      builder: (context, plansMap, _) {
        final activePlans = KhatmaType.values
            .map((t) => plansMap[t] ?? KhatmaPlanModel(type: t))
            .where((p) => p.isActive)
            .toList();

        if (activePlans.isEmpty) {
          return InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const KhatmaScreen()),
              );
            },
            borderRadius: BorderRadius.circular(18.r),
            child: Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: primary.withOpacity(0.22)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 12.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Icon(
                      Icons.auto_stories_rounded,
                      color: primary,
                      size: 26.sp,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ابدأ ختمتك (تلاوة • حفظ • مراجعة)',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'بالصفحات أو بالآيات أو بالأرباع — متابعة مباشرة من المصحف',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16.sp,
                    color: primary,
                  ),
                ],
              ),
            ),
          );
        }

        final currentPlan = activePlans.firstWhere(
          (p) => p.type == _selectedType,
          orElse: () => activePlans.first,
        );
        final accent = currentPlan.isTodayWirdCompleted
            ? AppColorManager.success
            : primary;
        final unitLabel = KhatmaPlanModel.unitSingular(currentPlan.unit);

        return InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => KhatmaScreen(initialType: currentPlan.type),
              ),
            );
          },
          borderRadius: BorderRadius.circular(18.r),
          child: Container(
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: accent.withOpacity(0.28)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (activePlans.length > 1) ...[
                  Row(
                    children: activePlans.map((p) {
                      final selected = p.type == currentPlan.type;
                      return Padding(
                        padding: EdgeInsetsDirectional.only(end: 6.w),
                        child: ChoiceChip(
                          label: Text(
                            KhatmaPlanModel.typeShortLabel(p.type),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: selected ? Colors.white : null,
                            ),
                          ),
                          selected: selected,
                          selectedColor: primary,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) =>
                              setState(() => _selectedType = p.type),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 8.h),
                ],
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        currentPlan.isTodayWirdCompleted
                            ? Icons.verified_rounded
                            : Icons.menu_book_rounded,
                        color: accent,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            KhatmaPlanModel.typeLabel(currentPlan.type),
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            currentPlan.isTodayWirdCompleted
                                ? 'أتممت ورد اليوم ✓ • الختمة ${(currentPlan.overallProgress * 100).round()}%'
                                : '$unitLabel ${currentPlan.currentPosition} • متبقي ${currentPlan.todayRemainingPages} $unitLabel اليوم',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (currentPlan.streakDays > 0)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColorManager.accentOrange.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              color: AppColorManager.accentOrange,
                              size: 14.sp,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              '${currentPlan.streakDays}',
                              style: TextStyle(
                                color: AppColorManager.accentOrange,
                                fontWeight: FontWeight.bold,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 12.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: LinearProgressIndicator(
                    value: currentPlan.todayProgress,
                    minHeight: 7.h,
                    backgroundColor: accent.withOpacity(0.14),
                    color: accent,
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Text(
                      '${currentPlan.todayReadCount} / ${currentPlan.dailyTarget} $unitLabel',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton.icon(
                      onPressed: () => _openWirdInMushaf(currentPlan),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      icon: Icon(Icons.play_arrow_rounded, size: 18.sp),
                      label: Text(
                        currentPlan.isTodayWirdCompleted
                            ? 'مواصلة'
                            : 'أكمل وردك',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
