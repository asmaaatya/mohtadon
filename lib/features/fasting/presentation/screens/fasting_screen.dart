import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/fasting_service.dart';
import 'package:mohtadon/core/services/location_service.dart';
import 'package:mohtadon/core/services/prayer_timings_cache.dart';
import 'package:mohtadon/core/services/seasonal_tools_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

class FastingScreen extends StatefulWidget {
  const FastingScreen({super.key, this.todayMaghribRaw});

  /// Optional raw Maghrib time string (e.g. "17:12 (EET)") for Iftar countdown.
  final String? todayMaghribRaw;

  @override
  State<FastingScreen> createState() => _FastingScreenState();
}

class _FastingScreenState extends State<FastingScreen> {
  String? _maghribRaw;

  @override
  void initState() {
    super.initState();
    _maghribRaw = widget.todayMaghribRaw;
    if (_maghribRaw == null || _maghribRaw!.isEmpty) {
      unawaited(_loadCachedMaghrib());
    }
  }

  Future<void> _loadCachedMaghrib() async {
    try {
      final coords = await LocationService.getSavedCoordinates();
      final cached = await PrayerTimingsCache.load(
        date: DateTime.now(),
        latitude: coords.latitude,
        longitude: coords.longitude,
      );
      if (cached != null && cached.maghrib.isNotEmpty && mounted) {
        setState(() => _maghribRaw = cached.maghrib);
      }
    } catch (_) {
      // Optional enhancement; safe to ignore when not cached yet.
    }
  }

  String? _iftarRemainingLabel(DateTime now) {
    final raw = _maghribRaw;
    if (raw == null || raw.isEmpty) return null;
    final maghrib = AppConstants.parsePrayerTime(raw, now);
    if (maghrib == null) return null;
    final maghribFormatted = DateFormat('hh:mm a', 'ar').format(maghrib);
    if (!maghrib.isAfter(now)) {
      return 'حان وقت الإفطار ($maghribFormatted) — تقبّل الله صيامك';
    }
    final diff = maghrib.difference(now);
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return 'متبقي على الإفطار ($maghribFormatted): $h ساعة و $m دقيقة';
  }

  @override
  Widget build(BuildContext context) {
    final fastingService = di<FastingService>();
    final seasonalService = di<SeasonalToolsService>();
    final primary = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColorManager.primaryLight : primary;
    final now = DateTime.now();
    final hijriNow = HijriCalendar.fromDate(now);
    final todayHijri = FastingService.hijriDateLabel(now);
    final todayOccasion = FastingService.occasionForDate(now);
    final isForbidden = FastingService.isForbiddenFastingDay(now);
    final upcoming = FastingService.upcomingSunnahDays(now);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('متابعة الصيام')),
        body: ValueListenableBuilder<FastingState>(
          valueListenable: fastingService.state,
          builder: (context, state, _) {
            final isFastingToday = state.isFastingToday;
            final todayType = state.todayFastingType;
            final monthCount = state.fastedCountInMonth(now);
            final yearCount = state.fastedCountInYear(now.year);
            final shawwalCount = hijriNow.hMonth == 10
                ? state.shawwalFastedCount(hijriNow.hYear)
                : null;
            final iftarLabel = isFastingToday
                ? _iftarRemainingLabel(now)
                : null;

            return SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Hero Banner (Today's Fasting Status + Quick Action)
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isFastingToday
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
                              (isFastingToday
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
                                    isFastingToday
                                        ? 'صائم اليوم بحمد الله 🌙'
                                        : 'متابعة الصيام',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    todayHijri,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 12.sp,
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
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Text(
                                'الشهر: $monthCount • العام: $yearCount',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (todayOccasion != null) ...[
                          SizedBox(height: 10.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  color: Colors.white,
                                  size: 15.sp,
                                ),
                                SizedBox(width: 6.w),
                                Flexible(
                                  child: Text(
                                    todayOccasion,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (shawwalCount != null) ...[
                          SizedBox(height: 8.h),
                          Text(
                            'الست من شوال: $shawwalCount / 6 أيام',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.95),
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (iftarLabel != null) ...[
                          SizedBox(height: 10.h),
                          Text(
                            iftarLabel,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                        SizedBox(height: 14.h),
                        if (isForbidden)
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              'اليوم يوم عيد / تشريق — كل عام وأنتم بخير، يُنهى عن الصيام فيه.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.sp,
                              ),
                            ),
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: isFastingToday
                                        ? AppColorManager.success
                                        : AppColorManager.primary,
                                    elevation: 0,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 11.h,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                  ),
                                  onPressed: () => _handleToggleTodayFasting(
                                    context,
                                    fastingService,
                                    state,
                                    now,
                                    hijriNow,
                                  ),
                                  icon: Icon(
                                    isFastingToday
                                        ? Icons.check_circle_rounded
                                        : Icons.nights_stay_rounded,
                                    size: 20.sp,
                                  ),
                                  label: Text(
                                    isFastingToday
                                        ? '${FastingService.typeLabel(todayType!)} ✓ (اضغط للإلغاء)'
                                        : 'أنا صائم اليوم',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        if (isFastingToday) ...[
                          SizedBox(height: 10.h),
                          InkWell(
                            onTap: () async {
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
                            borderRadius: BorderRadius.circular(12.r),
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'دعاء الإفطار (اضغط للنسخ)',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    FastingService.iftarDuaa,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.amiri(
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),

                  // 2. Qada Fasting Card (Ramadan / Vow Makeup Days)
                  _buildQadaFastingCard(
                    context,
                    service: fastingService,
                    state: state,
                    accent: accent,
                    isDark: isDark,
                  ),
                  SizedBox(height: 18.h),

                  // 3. Upcoming Sunnah Fasting Opportunities (Hijri-Aware)
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        color: accent,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          'الأيام الفاضلة القادمة للصيام',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  ...upcoming.map((day) {
                    final isSameToday =
                        day.date.year == now.year &&
                        day.date.month == now.month &&
                        day.date.day == now.day;
                    final fasted = state.isFastingDate(day.date);
                    final gregLabel = DateFormat(
                      'EEEE، d MMMM',
                      'ar',
                    ).format(day.date);

                    return Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: fasted
                              ? AppColorManager.success.withOpacity(
                                  isDark ? 0.14 : 0.08,
                                )
                              : Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: fasted
                                ? AppColorManager.success.withOpacity(0.45)
                                : (day.isWhiteDay
                                      ? AppColorManager.duaaAccent.withOpacity(
                                          0.45,
                                        )
                                      : accent.withOpacity(0.16)),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: BoxDecoration(
                                color:
                                    (day.isWhiteDay
                                            ? AppColorManager.duaaAccent
                                            : accent)
                                        .withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                day.isWhiteDay
                                    ? Icons.brightness_3_rounded
                                    : Icons.event_available_rounded,
                                color: day.isWhiteDay
                                    ? AppColorManager.duaaAccent
                                    : accent,
                                size: 20.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    day.occasion,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    '$gregLabel • ${day.hijriLabel}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: isDark
                                          ? Colors.white60
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSameToday)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (fasted
                                              ? AppColorManager.success
                                              : accent)
                                          .withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Text(
                                  fasted ? 'صائم ✓' : 'اليوم',
                                  style: TextStyle(
                                    color: fasted
                                        ? AppColorManager.success
                                        : accent,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                  SizedBox(height: 14.h),

                  // 4. Opt-in Sunnah & Seasonal Reminders (Synced with SeasonalToolsService)
                  ValueListenableBuilder<SeasonalToolsState>(
                    valueListenable: seasonalService.state,
                    builder: (context, seasonalState, _) {
                      return Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          side: BorderSide(color: accent.withOpacity(0.16)),
                        ),
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: const Text('تذكير صيام الإثنين والخميس'),
                              subtitle: const Text(
                                'إشعار لطيف ليلة الإثنين والخميس الساعة 8 مساءً',
                              ),
                              secondary: Icon(
                                Icons.notifications_active_outlined,
                                color: accent,
                              ),
                              value: seasonalState.mondayThursdayEnabled,
                              activeThumbColor: accent,
                              onChanged:
                                  seasonalService.setMondayThursdayEnabled,
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              title: const Text(
                                'تذكير الأيام البيض (13، 14، 15 هـ)',
                              ),
                              subtitle: const Text(
                                'تذكير ليلة اليوم الثالث عشر من كل شهر هجري',
                              ),
                              secondary: Icon(
                                Icons.brightness_3_outlined,
                                color: accent,
                              ),
                              value: seasonalState.whiteDaysEnabled,
                              activeThumbColor: accent,
                              onChanged: seasonalService.setWhiteDaysEnabled,
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              title: const Text('وضع رمضان والعشر الأواخر'),
                              subtitle: const Text(
                                'إظهار بطاقة السحور والإفطار ودعاء ليلة القدر في الرئيسية',
                              ),
                              secondary: Icon(
                                Icons.mosque_outlined,
                                color: accent,
                              ),
                              value: seasonalState.ramadanModeEnabled,
                              activeThumbColor: accent,
                              onChanged: seasonalService.setRamadanModeEnabled,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 18.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQadaFastingCard(
    BuildContext context, {
    required FastingService service,
    required FastingState state,
    required Color accent,
    required bool isDark,
  }) {
    final remaining = state.qadaRemaining;

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: accent.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(9.w),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.history_toggle_off_rounded,
                  color: accent,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'صيام القضاء (رمضان / نذر)',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      remaining > 0
                          ? 'المتبقي عليك: $remaining يوم • تم قضاء ${state.qadaCompletedTotal}'
                          : (state.qadaCompletedTotal > 0
                                ? 'الحمد لله! أتممت قضاء ${state.qadaCompletedTotal} يوم ✓'
                                : 'لا توجد أيام قضاء مسجلة حالياً'),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: remaining == 0 && state.qadaCompletedTotal > 0
                            ? AppColorManager.success
                            : (isDark ? Colors.white60 : Colors.grey.shade600),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'تعديل أيام القضاء',
                icon: Icon(Icons.edit_outlined, color: accent),
                onPressed: () =>
                    _showSetQadaDaysDialog(context, service, remaining),
              ),
            ],
          ),
          if (remaining > 0) ...[
            SizedBox(height: 12.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: LinearProgressIndicator(
                value: state.qadaProgress,
                minHeight: 7.h,
                backgroundColor: accent.withOpacity(0.14),
                color: AppColorManager.success,
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: () async {
                      unawaited(HapticFeedback.mediumImpact());
                      final ok = await service.markOneQadaDayDone();
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColorManager.success,
                            content: Text(
                              'تقبّل الله! تم احتساب يوم قضاء صيام ✓',
                            ),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    icon: Icon(Icons.check_rounded, size: 18.sp),
                    label: Text(
                      'صمت يوم قضاء ✓',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (state.lastUndo != null) ...[
                  SizedBox(width: 8.w),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    onPressed: service.undoLastAction,
                    icon: Icon(Icons.undo_rounded, size: 18.sp),
                    label: const Text('تراجع'),
                  ),
                ],
              ],
            ),
          ] else ...[
            SizedBox(height: 12.h),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: accent.withOpacity(0.45)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              onPressed: () =>
                  _showSetQadaDaysDialog(context, service, remaining),
              icon: const Icon(Icons.add_rounded),
              label: const Text('تسجيل أيام قضاء صيام'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handleToggleTodayFasting(
    BuildContext context,
    FastingService service,
    FastingState state,
    DateTime now,
    HijriCalendar hijriNow,
  ) async {
    unawaited(HapticFeedback.lightImpact());
    if (state.isFastingToday) {
      await service.toggleFastingForDate(
        date: now,
        type: state.todayFastingType ?? FastingType.sunnah,
      );
      return;
    }

    if (hijriNow.hMonth == 9) {
      await service.toggleFastingForDate(date: now, type: FastingType.ramadan);
      return;
    }

    if (state.qadaRemaining > 0) {
      await showModalBottomSheet<void>(
        context: context,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
        ),
        builder: (sheetCtx) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'اختر نية صيام اليوم 🌙',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ListTile(
                      leading: const Icon(
                        Icons.history_toggle_off_rounded,
                        color: AppColorManager.primary,
                      ),
                      title: const Text('صيام قضاء'),
                      subtitle: Text(
                        'يخصم يوماً من أيام القضاء المتبقية (${state.qadaRemaining} يوم)',
                      ),
                      onTap: () async {
                        Navigator.pop(sheetCtx);
                        await service.toggleFastingForDate(
                          date: now,
                          type: FastingType.qada,
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColorManager.success,
                      ),
                      title: const Text('صيام سُنّة / تطوع'),
                      subtitle: const Text(
                        'الإثنين والخميس، الأيام البيض، أو تطوع عام',
                      ),
                      onTap: () async {
                        Navigator.pop(sheetCtx);
                        await service.toggleFastingForDate(
                          date: now,
                          type: FastingType.sunnah,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      return;
    }

    final occasion = FastingService.occasionForDate(now);
    await service.toggleFastingForDate(
      date: now,
      type: occasion != null ? FastingType.sunnah : FastingType.voluntary,
    );
  }

  Future<void> _showSetQadaDaysDialog(
    BuildContext context,
    FastingService service,
    int currentRemaining,
  ) async {
    final ctrl = TextEditingController(text: '$currentRemaining');
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (ctx, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                title: const Text('أيام قضاء الصيام'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 6.w,
                      runSpacing: 6.h,
                      children: [3, 5, 7, 10, 15, 30].map((preset) {
                        return ActionChip(
                          label: Text('$preset أيام'),
                          onPressed: () {
                            setDialogState(() {
                              ctrl.text = '$preset';
                            });
                          },
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 14.h),
                    TextField(
                      controller: ctrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'عدد الأيام المتبقية عليك',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text('إلغاء'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final parsed = int.tryParse(ctrl.text.trim()) ?? 0;
                      await service.setQadaDays(parsed);
                      if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                    },
                    child: const Text('حفظ'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
    ctrl.dispose();
  }
}
