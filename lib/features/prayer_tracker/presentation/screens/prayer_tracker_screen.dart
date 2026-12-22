import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mohtadon/core/services/prayer_settings_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/widgets/app_shimmer.dart';
import 'package:mohtadon/features/prayer_tracker/presentation/controllers/prayer_tracker_cubit.dart';
import 'package:mohtadon/features/prayer_tracker/presentation/screens/prayer_settings_screen.dart';

class PrayerTrackerScreen extends StatefulWidget {
  const PrayerTrackerScreen({
    super.key,
    this.showBackButton = false,
    this.isActive = true,
  });

  final bool showBackButton;
  final bool isActive;

  @override
  State<PrayerTrackerScreen> createState() => _PrayerTrackerScreenState();
}

class _PrayerTrackerScreenState extends State<PrayerTrackerScreen> {
  late final PrayerTrackerCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = PrayerTrackerCubit();
    if (widget.isActive) {
      unawaited(_cubit.init());
    }
  }

  @override
  void didUpdateWidget(covariant PrayerTrackerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      unawaited(_cubit.onTabVisible());
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final today = DateTime.now();

    return BlocProvider.value(
      value: _cubit,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: widget.showBackButton,
            title: const Text('متابعة الصلوات'),
            actions: [
              IconButton(
                tooltip: 'إعدادات الأذان ووضع السفر',
                icon: const Icon(Icons.tune_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PrayerSettingsScreen(
                        onSettingsChanged: _cubit.rescheduleAzan,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: BlocBuilder<PrayerTrackerCubit, PrayerTrackerState>(
            builder: (context, state) {
              final monthLabel = DateFormat(
                'MMMM yyyy',
                'ar',
              ).format(state.selectedDate);
              final fullDateLabel = DateFormat(
                'EEEE, d MMMM y',
                'ar',
              ).format(state.selectedDate);

              return RefreshIndicator(
                color: primary,
                onRefresh: () =>
                    _cubit.selectDate(state.selectedDate, forceRefresh: true),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Daily Progress Banner
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primary, primary.withOpacity(0.82)],
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                          ),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    fullDateLabel,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Text(
                                    '${state.performedCount} / 5',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 14.h),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: LinearProgressIndicator(
                                value: state.performedCount / 5,
                                minHeight: 8.h,
                                backgroundColor: Colors.white.withOpacity(0.25),
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              state.performedCount == 5
                                  ? 'بارك الله فيك! أتممت جميع صلوات اليوم'
                                  : 'حافظ على صلواتك الخمس في وقتها',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.92),
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),

                      // Weekly Calendar Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => _cubit.shiftWeek(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          Text(
                            monthLabel,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _cubit.shiftWeek(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),

                      // 7-Day Strip
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: state.weekDays.map((day) {
                          final isSelected =
                              day.year == state.selectedDate.year &&
                              day.month == state.selectedDate.month &&
                              day.day == state.selectedDate.day;
                          final isToday =
                              day.year == today.year &&
                              day.month == today.month &&
                              day.day == today.day;

                          return Expanded(
                            child: GestureDetector(
                              onTap: () => _cubit.selectDate(day),
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 2.w),
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? primary
                                      : (isToday
                                            ? primary.withOpacity(0.12)
                                            : Theme.of(context).cardColor),
                                  borderRadius: BorderRadius.circular(14.r),
                                  border: Border.all(
                                    color: isSelected || isToday
                                        ? primary
                                        : Colors.grey.withOpacity(0.2),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      DateFormat('E', 'ar').format(day),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: isSelected
                                            ? Colors.white.withOpacity(0.9)
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      '${day.day}',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? Colors.white : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 20.h),

                      // Prayers List / Shimmer Loading / Error State
                      if (state.isLoading)
                        const _PrayerListShimmer()
                      else if (state.errorMessage != null ||
                          state.prayers.isEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 28.h,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(
                              color: primary.withOpacity(0.15),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_off_rounded,
                                size: 42.sp,
                                color: primary.withOpacity(0.75),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                state.errorMessage ??
                                    'لم يتم تحميل مواقيت الصلاة بعد.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 14.sp),
                              ),
                              SizedBox(height: 14.h),
                              FilledButton.icon(
                                onPressed: () => _cubit.selectDate(
                                  state.selectedDate,
                                  forceRefresh: true,
                                ),
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('إعادة المحاولة'),
                              ),
                            ],
                          ),
                        )
                      else
                        ...state.prayers.map((salah) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: InkWell(
                              onTap: () {
                                if (salah.isEditable) {
                                  _cubit.togglePrayer(salah.key);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'لم يدخل وقت صلاة ${salah.arabicName} بعد (موعدها ${salah.time})',
                                      ),
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(16.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: salah.isPerformed
                                      ? Colors.green.withOpacity(0.08)
                                      : Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: salah.isPerformed
                                        ? Colors.green.withOpacity(0.45)
                                        : primary.withOpacity(0.15),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      salah.isPerformed
                                          ? Icons.check_circle_rounded
                                          : (salah.isEditable
                                                ? Icons
                                                      .radio_button_unchecked_rounded
                                                : Icons.schedule_rounded),
                                      color: salah.isPerformed
                                          ? Colors.green
                                          : (salah.isEditable
                                                ? primary
                                                : Colors.grey),
                                      size: 28.sp,
                                    ),
                                    SizedBox(width: 14.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'صلاة ${salah.arabicName}',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.bold,
                                              color: salah.isEditable
                                                  ? null
                                                  : Colors.grey.shade600,
                                            ),
                                          ),
                                          if (!salah.isEditable)
                                            Text(
                                              'لم يحن وقتها بعد',
                                              style: TextStyle(
                                                fontSize: 11.sp,
                                                color: Colors.grey.shade500,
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
                                        color: primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                      ),
                                      child: Text(
                                        salah.time,
                                        style: TextStyle(
                                          color: primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.sp,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    ValueListenableBuilder<PrayerSettingsState>(
                                      valueListenable:
                                          di<PrayerSettingsService>().state,
                                      builder: (context, settings, _) {
                                        final mode = settings.modeFor(
                                          salah.key,
                                        );
                                        final icon = switch (mode) {
                                          PrayerAlertMode.fullAzan =>
                                            Icons.volume_up_rounded,
                                          PrayerAlertMode.preAlert =>
                                            Icons.alarm_on_rounded,
                                          PrayerAlertMode.silent =>
                                            Icons.notifications_none_rounded,
                                          PrayerAlertMode.off =>
                                            Icons.notifications_off_outlined,
                                        };
                                        return IconButton(
                                          tooltip:
                                              PrayerSettingsService.modeLabel(
                                                mode,
                                              ),
                                          icon: Icon(
                                            icon,
                                            size: 20.sp,
                                            color: mode == PrayerAlertMode.off
                                                ? Colors.grey
                                                : primary,
                                          ),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                          onPressed: () async {
                                            final svc =
                                                di<PrayerSettingsService>();
                                            await svc.cyclePrayerMode(
                                              salah.key,
                                            );
                                            await _cubit.rescheduleAzan();
                                            if (!context.mounted) return;
                                            final nextMode = svc.state.value
                                                .modeFor(salah.key);
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'صلاة ${salah.arabicName}: ${PrayerSettingsService.modeLabel(nextMode)}',
                                                ),
                                                duration: const Duration(
                                                  seconds: 1,
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                      SizedBox(height: 12.h),

                      // Azan Notifications Toggle Card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          side: BorderSide(color: primary.withOpacity(0.15)),
                        ),
                        child: SwitchListTile(
                          title: const Text('تنبيهات مواقيت الصلاة والأذان'),
                          subtitle: const Text(
                            'إرسال إشعار محلي عند دخول وقت كل صلاة',
                          ),
                          secondary: Icon(
                            Icons.notifications_active_outlined,
                            color: primary,
                          ),
                          value: state.azanEnabled,
                          activeThumbColor: primary,
                          onChanged: _cubit.toggleAzanNotifications,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PrayerListShimmer extends StatelessWidget {
  const _PrayerListShimmer();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Column(
      children: List<Widget>.generate(5, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: primary.withOpacity(0.12)),
            ),
            child: AppShimmer(
              child: Row(
                children: [
                  ShimmerBox(width: 28.w, height: 28.w, shape: BoxShape.circle),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(
                          width: index.isEven ? 110.w : 92.w,
                          height: 16.h,
                          borderRadius: 6.r,
                        ),
                        SizedBox(height: 6.h),
                        ShimmerBox(
                          width: 72.w,
                          height: 10.h,
                          borderRadius: 4.r,
                        ),
                      ],
                    ),
                  ),
                  ShimmerBox(width: 72.w, height: 30.h, borderRadius: 10.r),
                  SizedBox(width: 10.w),
                  ShimmerBox(width: 22.w, height: 22.w, shape: BoxShape.circle),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
