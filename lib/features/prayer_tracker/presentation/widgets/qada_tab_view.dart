import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mohtadon/core/services/prayer_extras_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

class QadaTabView extends StatelessWidget {
  const QadaTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final service = di<PrayerExtrasService>();
    final primary = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColorManager.primaryLight : primary;

    return ValueListenableBuilder<PrayerExtrasState>(
      valueListenable: service.state,
      builder: (context, state, _) {
        final totalRemaining = state.totalQadaRemaining;

        if (totalRemaining == 0) {
          return _buildEmptyOrCompletedView(
            context,
            state: state,
            service: service,
            accent: accent,
            isDark: isDark,
          );
        }

        final approxDays = (totalRemaining / 5).ceil();
        final finishDate = state.estimatedQadaFinishDate;
        final finishLabel = finishDate != null
            ? DateFormat('d MMMM y', 'ar').format(finishDate)
            : '';

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand Teal Qada Progress Hero Banner
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColorManager.primary,
                      AppColorManager.primaryLight,
                    ],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColorManager.primary.withOpacity(0.24),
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
                                'خطة قضاء الفوائت',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'المتبقي $totalRemaining صلاة (≈ $approxDays يوم)',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.92),
                                  fontSize: 13.sp,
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
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Text(
                            'اليوم: ${state.qadaCompletedToday}',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: LinearProgressIndicator(
                        value: state.qadaProgress,
                        minHeight: 8.h,
                        backgroundColor: Colors.white.withOpacity(0.25),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'تم قضاء ${state.qadaCompletedTotal} من ${state.totalQadaPlanned} صلاة • وتيرتك: ${state.qadaDailyGoal} / يوم',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.92),
                              fontSize: 11.sp,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _showDailyGoalDialog(
                            context,
                            service,
                            state.qadaDailyGoal,
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.speed_rounded,
                                  color: Colors.white,
                                  size: 14.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'تعديل الوتيرة',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (finishLabel.isNotEmpty) ...[
                      SizedBox(height: 6.h),
                      Text(
                        'الإتمام المتوقع: $finishLabel (خلال ${state.estimatedQadaDaysRemaining} يوم)',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.95),
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 14.h),

              // Quick Action Row: Full Day Makeup + Manage + Undo
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      onPressed: () async {
                        unawaited(HapticFeedback.mediumImpact());
                        final count = await service.markFullDayQada();
                        if (!context.mounted || count == 0) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColorManager.success,
                            content: Text(
                              'تقبّل الله! تم قضاء يوم كامل ($count صلوات) ✓',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: Icon(Icons.done_all_rounded, size: 20.sp),
                      label: Text(
                        'قضاء يوم كامل (5)',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        side: BorderSide(color: accent.withOpacity(0.45)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      onPressed: () =>
                          _showManageQadaSheet(context, service, state),
                      icon: Icon(Icons.add_rounded, size: 18.sp),
                      label: Text(
                        'إضافة / تعديل',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              if (state.lastUndo != null) ...[
                SizedBox(height: 8.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: () async {
                      final ok = await service.undoLastQadaAction();
                      if (ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم التراجع عن آخر خطوة'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                    icon: Icon(Icons.undo_rounded, size: 18.sp),
                    label: Text(
                      'تراجع: ${state.lastUndo!.description}',
                      style: TextStyle(fontSize: 12.sp),
                    ),
                  ),
                ),
              ],
              SizedBox(height: 12.h),

              // 5 Individual Prayer Qada Cards
              ...PrayerExtrasState.prayerKeys.map((key) {
                final rem = state.qadaRemaining[key] ?? 0;
                final isDone = rem == 0;
                final name = PrayerExtrasState.prayerArabicName(key);

                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
                    ),
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColorManager.success.withOpacity(
                              isDark ? 0.14 : 0.08,
                            )
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: isDone
                            ? AppColorManager.success.withOpacity(0.45)
                            : accent.withOpacity(0.18),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42.w,
                          height: 42.w,
                          decoration: BoxDecoration(
                            color: (isDone ? AppColorManager.success : accent)
                                .withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isDone
                                ? Icons.check_circle_rounded
                                : Icons.history_toggle_off_rounded,
                            color: isDone ? AppColorManager.success : accent,
                            size: 22.sp,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'صلاة $name',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                isDone
                                    ? 'تم قضاؤها بالكامل بحمد الله ✓'
                                    : 'المتبقي: $rem صلاة',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: isDone
                                      ? AppColorManager.success
                                      : (isDark
                                            ? Colors.white60
                                            : Colors.grey.shade600),
                                  fontWeight: isDone
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isDone)
                          FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              backgroundColor: accent.withOpacity(0.14),
                              foregroundColor: accent,
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 8.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            onPressed: () async {
                              unawaited(HapticFeedback.lightImpact());
                              await service.markQadaPrayed(key);
                            },
                            icon: Icon(Icons.check_rounded, size: 17.sp),
                            label: Text(
                              '+1 قضيتها',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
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

  Widget _buildEmptyOrCompletedView(
    BuildContext context, {
    required PrayerExtrasState state,
    required PrayerExtrasService service,
    required Color accent,
    required bool isDark,
  }) {
    final hasHistory = state.qadaCompletedTotal > 0;
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: accent.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Container(
                  width: 68.w,
                  height: 68.w,
                  decoration: BoxDecoration(
                    color: (hasHistory ? AppColorManager.success : accent)
                        .withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    hasHistory
                        ? Icons.verified_rounded
                        : Icons.event_available_rounded,
                    color: hasHistory ? AppColorManager.success : accent,
                    size: 38.sp,
                  ),
                ),
                SizedBox(height: 14.h),
                Text(
                  hasHistory
                      ? 'الحمد لله! أتممت جميع الفوائت المسجلة'
                      : 'لا توجد صلوات فائتة مسجلة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  hasHistory
                      ? 'تقبّل الله منك! إجمالي ما قضيته حتى الآن: ${state.qadaCompletedTotal} صلاة.'
                      : 'يمكنك تنظيم قضاء أي صلوات فائتة بهدوء وبخطة يومية مرنة تناسب وقتك بدون ضغط.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    height: 1.5,
                    color: isDark ? Colors.white70 : Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 20.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: () =>
                        _showDurationCalculatorDialog(context, service),
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text(
                      'حاسبة سريعة بالمدة (أيام / شهور / سنوات)',
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 13.h),
                      side: BorderSide(color: accent.withOpacity(0.45)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: () =>
                        _showManualCountsDialog(context, service, state),
                    icon: const Icon(Icons.edit_note_rounded),
                    label: const Text('إدخال يدوي لعدد كل صلاة'),
                  ),
                ),
                if (state.lastUndo != null) ...[
                  SizedBox(height: 10.h),
                  TextButton.icon(
                    onPressed: service.undoLastQadaAction,
                    icon: const Icon(Icons.undo_rounded),
                    label: Text('تراجع: ${state.lastUndo!.description}'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showManageQadaSheet(
    BuildContext context,
    PrayerExtrasService service,
    PrayerExtrasState state,
  ) async {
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
                    'إدارة خطة قضاء الفوائت',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  ListTile(
                    leading: const Icon(Icons.calculate_outlined),
                    title: const Text('إضافة مدة بالحاسبة السريعة'),
                    subtitle: const Text('إضافة أيام أو شهور أو سنوات فائتة'),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      unawaited(
                        _showDurationCalculatorDialog(context, service),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.edit_note_rounded),
                    title: const Text('تعديل عدد كل صلاة يدوياً'),
                    subtitle: const Text(
                      'تحديد المتبقي للفجر والظهر والعصر...',
                    ),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      unawaited(
                        _showManualCountsDialog(context, service, state),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.speed_rounded),
                    title: const Text('تعديل الوتيرة اليومية'),
                    subtitle: Text(
                      'الحالية: ${state.qadaDailyGoal} صلوات يومياً',
                    ),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      unawaited(
                        _showDailyGoalDialog(
                          context,
                          service,
                          state.qadaDailyGoal,
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColorManager.error,
                    ),
                    title: const Text(
                      'تصفير خطة الفوائت',
                      style: TextStyle(color: AppColorManager.error),
                    ),
                    onTap: () {
                      Navigator.pop(sheetCtx);
                      unawaited(_confirmResetQada(context, service));
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDurationCalculatorDialog(
    BuildContext context,
    PrayerExtrasService service,
  ) async {
    final daysCtrl = TextEditingController(text: '0');
    final monthsCtrl = TextEditingController(text: '0');
    final yearsCtrl = TextEditingController(text: '0');

    int computeTotalDays() {
      final d = int.tryParse(daysCtrl.text.trim()) ?? 0;
      final m = int.tryParse(monthsCtrl.text.trim()) ?? 0;
      final y = int.tryParse(yearsCtrl.text.trim()) ?? 0;
      return (d < 0 ? 0 : d) + (m < 0 ? 0 : m) * 30 + (y < 0 ? 0 : y) * 365;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (ctx, setDialogState) {
              final totalDays = computeTotalDays();
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                title: const Text('حاسبة الفوائت بالمدة'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children:
                            [
                              ('يوم', 1, 0, 0),
                              ('3 أيام', 3, 0, 0),
                              ('أسبوع', 7, 0, 0),
                              ('شهر', 0, 1, 0),
                              ('سنة', 0, 0, 1),
                            ].map((preset) {
                              return ActionChip(
                                label: Text(preset.$1),
                                onPressed: () {
                                  setDialogState(() {
                                    daysCtrl.text = '${preset.$2}';
                                    monthsCtrl.text = '${preset.$3}';
                                    yearsCtrl.text = '${preset.$4}';
                                  });
                                },
                              );
                            }).toList(),
                      ),
                      SizedBox(height: 14.h),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: daysCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'أيام',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) => setDialogState(() {}),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: TextField(
                              controller: monthsCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'شهور',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) => setDialogState(() {}),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: TextField(
                              controller: yearsCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'سنوات',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) => setDialogState(() {}),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: AppColorManager.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          totalDays > 0
                              ? 'الإجمالي: $totalDays يوم (${totalDays * 5} صلاة موزعة على الفروض الخمسة)'
                              : 'اختر مدة سريعة أو أدخل عدد الأيام / الشهور / السنوات',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.sp),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text('إلغاء'),
                  ),
                  ElevatedButton(
                    onPressed: totalDays > 0
                        ? () async {
                            await service.addMissedDays(totalDays);
                            if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          }
                        : null,
                    child: const Text('إضافة للفوائت'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    daysCtrl.dispose();
    monthsCtrl.dispose();
    yearsCtrl.dispose();
  }

  Future<void> _showManualCountsDialog(
    BuildContext context,
    PrayerExtrasService service,
    PrayerExtrasState state,
  ) async {
    final ctrls = {
      for (final k in PrayerExtrasState.prayerKeys)
        k: TextEditingController(text: '${state.qadaRemaining[k] ?? 0}'),
    };

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
            ),
            title: const Text('عدد الفوائت لكل صلاة'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: PrayerExtrasState.prayerKeys.map((k) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: TextField(
                      controller: ctrls[k],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText:
                            'صلاة ${PrayerExtrasState.prayerArabicName(k)}',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final next = <String, int>{
                    for (final k in PrayerExtrasState.prayerKeys)
                      k: int.tryParse(ctrls[k]!.text.trim()) ?? 0,
                  };
                  await service.setMissedCounts(next);
                  if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        );
      },
    );

    for (final c in ctrls.values) {
      c.dispose();
    }
  }

  Future<void> _showDailyGoalDialog(
    BuildContext context,
    PrayerExtrasService service,
    int currentGoal,
  ) async {
    var selected = currentGoal;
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
                title: const Text('وتيرة القضاء اليومية'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$selected صلوات يومياً',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColorManager.primary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      selected == 5
                          ? 'صلاة فائتة مع كل فرض (يوم كامل يومياً)'
                          : (selected == 10
                                ? 'صلاتان مع كل فرض (يومان يومياً)'
                                : 'اختر وتيرة هادئة يسهل الاستمرار عليها'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.sp),
                    ),
                    Slider(
                      value: selected.toDouble(),
                      min: 1,
                      max: 20,
                      divisions: 19,
                      activeColor: AppColorManager.primary,
                      onChanged: (v) =>
                          setDialogState(() => selected = v.round()),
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
                      await service.setQadaDailyGoal(selected);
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
  }

  Future<void> _confirmResetQada(
    BuildContext context,
    PrayerExtrasService service,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.r),
            ),
            title: const Text('تصفير خطة الفوائت'),
            content: const Text(
              'سيتم مسح جميع أعداد الفوائت المسجلة. هل تريد المتابعة؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('إلغاء'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColorManager.error,
                ),
                onPressed: () async {
                  await service.resetQada();
                  if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                },
                child: const Text('تصفير'),
              ),
            ],
          ),
        );
      },
    );
  }
}
