import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mohtadon/core/services/prayer_extras_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

class NawafilTabView extends StatelessWidget {
  const NawafilTabView({
    required this.selectedDate,
    super.key,
    this.onResetToToday,
  });

  final DateTime selectedDate;
  final VoidCallback? onResetToToday;

  bool get _isToday {
    final now = DateTime.now();
    return selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final service = di<PrayerExtrasService>();
    final primary = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColorManager.primaryLight : primary;
    final dateKey = PrayerExtrasService.dateKeyOf(selectedDate);
    final dateLabel = DateFormat('EEEE, d MMMM y', 'ar').format(selectedDate);

    return ValueListenableBuilder<PrayerExtrasState>(
      valueListenable: service.state,
      builder: (context, state, _) {
        final rawatibRakaat = state.rawatibRakaatForDate(dateKey);
        final houseComplete = rawatibRakaat >= 12;
        final totalDoneItems = state.completedNawafilCount(dateKey);

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand Teal Hero Banner (12 Rakaat Rawatib Progress)
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: houseComplete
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
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (houseComplete
                                  ? AppColorManager.success
                                  : AppColorManager.primary)
                              .withOpacity(0.24),
                      blurRadius: 14.r,
                      offset: Offset(0, 6.h),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'السنن الرواتب ونوافل اليوم',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                dateLabel,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.88),
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Text(
                            '$rawatibRakaat / 12 ركعة',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: LinearProgressIndicator(
                        value: (rawatibRakaat / 12).clamp(0.0, 1.0),
                        minHeight: 8.h,
                        backgroundColor: Colors.white.withOpacity(0.25),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      houseComplete
                          ? 'ما شاء الله! أتممت 12 ركعة — بُني لك بيت في الجنة بإذن الله'
                          : '«من صلى اثنتي عشرة ركعة في يوم وليلة بُني له بهن بيت في الجنة»',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.95),
                        fontSize: 12.sp,
                        height: 1.4,
                      ),
                    ),
                    if (!_isToday && onResetToToday != null) ...[
                      SizedBox(height: 10.h),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.white.withOpacity(0.18),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 4.h,
                            ),
                          ),
                          onPressed: onResetToToday,
                          icon: Icon(Icons.today_rounded, size: 16.sp),
                          label: Text(
                            'العودة لليوم',
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // Section 1: Rawatib (12 Rakaat)
              _SectionTitle(
                icon: Icons.mosque_outlined,
                title: 'السنن الرواتب (12 ركعة)',
                badge: '$rawatibRakaat / 12',
                accent: accent,
              ),
              SizedBox(height: 10.h),
              ...PrayerExtrasService.rawatibDefinitions.map((def) {
                final done = state.isNaflDone(dateKey, def.key);
                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: _NaflPrayerCard(
                    def: def,
                    done: done,
                    accent: accent,
                    rakaatLabel: def.rakaat == 2
                        ? 'ركعتان'
                        : '${def.rakaat} ركعات',
                    onTap: () {
                      unawaited(HapticFeedback.lightImpact());
                      unawaited(
                        service.toggleNafl(
                          date: selectedDate,
                          naflKey: def.key,
                        ),
                      );
                    },
                  ),
                );
              }),

              SizedBox(height: 14.h),

              // Section 2: Voluntary Daily Prayers (Duha, Qiyam, Witr)
              _SectionTitle(
                icon: Icons.nights_stay_outlined,
                title: 'نوافل اليوم والليل',
                badge: '$totalDoneItems منجزة',
                accent: accent,
              ),
              SizedBox(height: 10.h),
              ...PrayerExtrasService.voluntaryDefinitions.map((def) {
                final done = state.isNaflDone(dateKey, def.key);
                final qiyamRakaat = state.qiyamRakaatForDate(dateKey);
                final witrRakaat = state.witrRakaatForDate(dateKey);

                final label = switch (def.key) {
                  'qiyam' => '$qiyamRakaat ركعات',
                  'witr' => witrRakaat == 1 ? 'ركعة' : '3 ركعات',
                  _ => '2–8 ركعات',
                };

                Widget? extraControls;
                if (def.key == 'qiyam') {
                  extraControls = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MiniStepButton(
                        icon: Icons.remove_rounded,
                        onTap: () => service.setQiyamRakaat(
                          date: selectedDate,
                          rakaat: qiyamRakaat - 2,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text(
                          '$qiyamRakaat ركعات',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: accent,
                          ),
                        ),
                      ),
                      _MiniStepButton(
                        icon: Icons.add_rounded,
                        onTap: () => service.setQiyamRakaat(
                          date: selectedDate,
                          rakaat: qiyamRakaat + 2,
                        ),
                      ),
                    ],
                  );
                } else if (def.key == 'witr') {
                  extraControls = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [1, 3].map((r) {
                      final selected = witrRakaat == r;
                      return Padding(
                        padding: EdgeInsetsDirectional.only(end: 6.w),
                        child: ChoiceChip(
                          label: Text(
                            r == 1 ? 'ركعة واحدة' : '3 ركعات',
                            style: TextStyle(fontSize: 11.sp),
                          ),
                          selected: selected,
                          selectedColor: accent.withOpacity(0.18),
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => service.setWitrRakaat(
                            date: selectedDate,
                            rakaat: r,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }

                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: _NaflPrayerCard(
                    def: def,
                    done: done,
                    accent: accent,
                    rakaatLabel: label,
                    extraControls: extraControls,
                    onTap: () {
                      unawaited(HapticFeedback.lightImpact());
                      unawaited(
                        service.toggleNafl(
                          date: selectedDate,
                          naflKey: def.key,
                        ),
                      );
                    },
                  ),
                );
              }),
              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.badge,
    required this.accent,
  });

  final IconData icon;
  final String title;
  final String badge;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: accent, size: 20.sp),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            badge,
            style: TextStyle(
              color: accent,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _NaflPrayerCard extends StatelessWidget {
  const _NaflPrayerCard({
    required this.def,
    required this.done,
    required this.accent,
    required this.rakaatLabel,
    required this.onTap,
    this.extraControls,
  });

  final NaflPrayerDefinition def;
  final bool done;
  final Color accent;
  final String rakaatLabel;
  final VoidCallback onTap;
  final Widget? extraControls;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: done
              ? AppColorManager.success.withOpacity(isDark ? 0.14 : 0.08)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: done
                ? AppColorManager.success.withOpacity(0.5)
                : accent.withOpacity(0.18),
            width: done ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  done
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: done ? AppColorManager.success : accent,
                  size: 26.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        def.title,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        def.subtitle,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: (done ? AppColorManager.success : accent)
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    rakaatLabel,
                    style: TextStyle(
                      color: done ? AppColorManager.success : accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              def.virtue,
              style: TextStyle(
                fontSize: 11.sp,
                color: isDark
                    ? Colors.white54
                    : AppColorManager.subtitleTealText,
              ),
            ),
            if (extraControls != null) ...[
              SizedBox(height: 8.h),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: extraControls,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniStepButton extends StatelessWidget {
  const _MiniStepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(5.w),
        decoration: BoxDecoration(
          color: primary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, size: 16.sp, color: primary),
      ),
    );
  }
}
