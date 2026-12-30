import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/azan_notification_service.dart';
import 'package:mohtadon/core/services/location_service.dart';
import 'package:mohtadon/core/services/prayer_settings_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

class PrayerSettingsScreen extends StatefulWidget {
  const PrayerSettingsScreen({super.key, this.onSettingsChanged});

  final VoidCallback? onSettingsChanged;

  @override
  State<PrayerSettingsScreen> createState() => _PrayerSettingsScreenState();
}

class _PrayerSettingsScreenState extends State<PrayerSettingsScreen> {
  Coordinates? _savedCoords;
  bool _refreshingLocation = false;
  bool? _exactAlarmAllowed;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSavedCoords());
    unawaited(_checkExactAlarmPermission());
  }

  Future<void> _checkExactAlarmPermission() async {
    final ok = await AzanNotificationService.canScheduleExactAlarms();
    if (mounted) setState(() => _exactAlarmAllowed = ok);
  }

  Future<void> _loadSavedCoords() async {
    final coords = await LocationService.getSavedCoordinates();
    if (!mounted) return;
    setState(() => _savedCoords = coords);
  }

  Future<void> _refreshLocationNow() async {
    setState(() => _refreshingLocation = true);
    final res = await LocationService.forceRefreshLocation();
    await _loadSavedCoords();
    if (!mounted) return;
    setState(() => _refreshingLocation = false);
    widget.onSettingsChanged?.call();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: res != null
            ? AppColorManager.success
            : AppColorManager.error,
        content: Text(
          res != null
              ? 'تم تحديث موقعك ومواقيت الصلاة والقبلة بنجاح ✓'
              : 'تعذر الوصول للموقع الجغرافي. تأكد من تفعيل GPS وصلاحية الموقع.',
        ),
      ),
    );
  }

  IconData _modeIcon(PrayerAlertMode mode) {
    return switch (mode) {
      PrayerAlertMode.fullAzan => Icons.volume_up_rounded,
      PrayerAlertMode.preAlert => Icons.alarm_on_rounded,
      PrayerAlertMode.silent => Icons.notifications_none_rounded,
      PrayerAlertMode.off => Icons.notifications_off_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final service = di<PrayerSettingsService>();
    final primary = Theme.of(context).primaryColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تنبيهات الصلاة ووضع السفر')),
        body: ValueListenableBuilder<PrayerSettingsState>(
          valueListenable: service.state,
          builder: (context, settings, _) {
            return ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                // Quick Presets Row
                Text(
                  'أوضاع سريعة',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    ActionChip(
                      avatar: Icon(
                        Icons.work_outline_rounded,
                        size: 16.sp,
                        color: primary,
                      ),
                      label: const Text('وضع العمل (الظهر والعصر صامت)'),
                      onPressed: () async {
                        await service.applyPresetWorkMode();
                        widget.onSettingsChanged?.call();
                      },
                    ),
                    ActionChip(
                      avatar: Icon(
                        Icons.volume_up_rounded,
                        size: 16.sp,
                        color: primary,
                      ),
                      label: const Text('الكل أذان'),
                      onPressed: () async {
                        await service.applyPresetAll(PrayerAlertMode.fullAzan);
                        widget.onSettingsChanged?.call();
                      },
                    ),
                    ActionChip(
                      avatar: Icon(
                        Icons.notifications_none_rounded,
                        size: 16.sp,
                        color: primary,
                      ),
                      label: const Text('الكل صامت'),
                      onPressed: () async {
                        await service.applyPresetAll(PrayerAlertMode.silent);
                        widget.onSettingsChanged?.call();
                      },
                    ),
                  ],
                ),
                SizedBox(height: 20.h),

                // Per-Prayer Alert Modes
                Text(
                  'تخصيص التنبيه لكل صلاة',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
                ...PrayerSettingsState.prayerKeys.map((key) {
                  final mode = settings.modeFor(key);
                  final arabicName = PrayerSettingsService.prayerArabicName(
                    key,
                  );

                  return Container(
                    margin: EdgeInsets.only(bottom: 10.h),
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: primary.withOpacity(0.16)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _modeIcon(mode),
                              color: mode == PrayerAlertMode.off
                                  ? Colors.grey
                                  : primary,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'صلاة $arabicName',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              PrayerSettingsService.modeLabel(mode),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: mode == PrayerAlertMode.off
                                    ? Colors.grey
                                    : primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Wrap(
                          spacing: 6.w,
                          runSpacing: 6.h,
                          children: PrayerAlertMode.values.map((option) {
                            final selected = option == mode;
                            return ChoiceChip(
                              label: Text(
                                PrayerSettingsService.modeLabel(option),
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: selected ? Colors.white : null,
                                ),
                              ),
                              selected: selected,
                              selectedColor: primary,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) async {
                                await service.setPrayerMode(key, option);
                                widget.onSettingsChanged?.call();
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                }),
                SizedBox(height: 16.h),

                // Travel Mode Card
                Text(
                  'وضع السفر وتحديث المدينة',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                    side: BorderSide(color: primary.withOpacity(0.18)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(14.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('التحديث التلقائي عند السفر'),
                          subtitle: const Text(
                            'تحديث المواقيت والقبلة والودجت تلقائياً عند الانتقال لأكثر من 20 كم',
                          ),
                          secondary: Icon(
                            Icons.flight_takeoff_rounded,
                            color: primary,
                          ),
                          value: settings.travelAutoUpdate,
                          activeThumbColor: primary,
                          onChanged: service.setTravelAutoUpdate,
                        ),
                        if (_savedCoords != null) ...[
                          Divider(height: 16.h),
                          Text(
                            'الإحداثيات المحفوظة حالياً: ${_savedCoords!.latitude.toStringAsFixed(3)}, ${_savedCoords!.longitude.toStringAsFixed(3)}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: 10.h),
                        ],
                        OutlinedButton.icon(
                          onPressed: _refreshingLocation
                              ? null
                              : _refreshLocationNow,
                          icon: _refreshingLocation
                              ? SizedBox(
                                  width: 16.w,
                                  height: 16.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.my_location_rounded),
                          label: Text(
                            _refreshingLocation
                                ? 'جاري تحديد الموقع...'
                                : 'تحديث الموقع والمواقيت الآن',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Azan Diagnostics & Test Section
                Text(
                  'اختبار وضبط دقة الأذان',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10.h),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                    side: BorderSide(color: primary.withOpacity(0.18)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(14.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _exactAlarmAllowed == false
                                  ? Icons.warning_amber_rounded
                                  : Icons.alarm_on_rounded,
                              color: _exactAlarmAllowed == false
                                  ? AppColorManager.duaaAccent
                                  : AppColorManager.success,
                              size: 20.sp,
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                _exactAlarmAllowed == false
                                    ? 'إذن المنبّهات الدقيقة غير مفعّل — قد يتأخر الأذان'
                                    : 'إذن المنبّهات الدقيقة مفعّل للأذان في وقته ✓',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (_exactAlarmAllowed == false)
                              TextButton(
                                onPressed: () async {
                                  await AzanNotificationService.requestExactAlarmPermission();
                                  await _checkExactAlarmPermission();
                                  widget.onSettingsChanged?.call();
                                },
                                child: const Text('تفعيل'),
                              ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  await AzanNotificationService.testAzanNow();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'تم إرسال إشعار اختبار الأذان الآن 🔊',
                                      ),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.volume_up_rounded,
                                  size: 18.sp,
                                ),
                                label: Text(
                                  'اختبار الأذان الآن',
                                  style: TextStyle(fontSize: 12.sp),
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await AzanNotificationService.scheduleTestAzanIn(
                                    const Duration(seconds: 10),
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'سيؤذن إشعار تجريبي بعد 10 ثوانٍ — جرّب إغلاق الشاشة ⏱️',
                                      ),
                                      duration: Duration(seconds: 3),
                                    ),
                                  );
                                },
                                icon: Icon(Icons.timer_outlined, size: 18.sp),
                                label: Text(
                                  'تجربة بعد 10 ث',
                                  style: TextStyle(fontSize: 12.sp),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
