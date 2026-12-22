import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';
import 'package:share_plus/share_plus.dart';

class AzkarDetailsScreen extends StatefulWidget {
  const AzkarDetailsScreen({
    super.key,
    required this.category,
    this.contextSlot,
    this.customTitle,
  });

  final AzkarCategoryModel category;
  final AzkarSlot? contextSlot;
  final String? customTitle;

  @override
  State<AzkarDetailsScreen> createState() => _AzkarDetailsScreenState();
}

class _AzkarDetailsScreenState extends State<AzkarDetailsScreen> {
  late List<int> _remainingCounts;
  bool _celebratedCompletion = false;

  @override
  void initState() {
    super.initState();
    _remainingCounts = widget.category.items.map((e) => e.count).toList();
  }

  void _decrement(int index) {
    if (_remainingCounts[index] <= 0) return;
    final habits = di<DailyHabitsService>();
    unawaited(habits.playTapFeedback());
    setState(() {
      _remainingCounts[index]--;
    });
    _syncSlotProgress();
  }

  void _resetAll() {
    setState(() {
      _remainingCounts = widget.category.items.map((e) => e.count).toList();
      _celebratedCompletion = false;
    });
    _syncSlotProgress();
  }

  void _syncSlotProgress() {
    final slot = widget.contextSlot;
    if (slot == null || widget.category.items.isEmpty) return;

    final completedCount = _remainingCounts.where((c) => c == 0).length;
    final progress = completedCount / widget.category.items.length;
    final isDone = completedCount == widget.category.items.length;

    unawaited(
      di<DailyHabitsService>().updateAzkarSlotProgress(
        slot: slot,
        progress: progress,
        isDone: isDone,
      ),
    );

    if (isDone && !_celebratedCompletion && mounted) {
      _celebratedCompletion = true;
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColorManager.success,
          content: Text(
            'ما شاء الله! أتممت ${widget.customTitle ?? widget.category.category} — تم تهدئة تذكير اليوم تلقائياً',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  IconData _feedbackIcon(TapFeedbackMode mode) {
    return switch (mode) {
      TapFeedbackMode.haptic => Icons.vibration_rounded,
      TapFeedbackMode.sound => Icons.volume_up_rounded,
      TapFeedbackMode.both => Icons.notifications_active_rounded,
      TapFeedbackMode.silent => Icons.volume_off_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final completedCount = _remainingCounts.where((c) => c == 0).length;
    final allDone =
        widget.category.items.isNotEmpty &&
        completedCount == widget.category.items.length;
    final habits = di<DailyHabitsService>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.customTitle ?? widget.category.category),
          actions: [
            ValueListenableBuilder<DailyHabitsState>(
              valueListenable: habits.state,
              builder: (context, habitsState, _) {
                final label = DailyHabitsService.feedbackModeLabel(
                  habitsState.feedbackMode,
                );
                return IconButton(
                  tooltip: 'نمط العداد: $label',
                  icon: Icon(_feedbackIcon(habitsState.feedbackMode)),
                  onPressed: () async {
                    await habits.cycleFeedbackMode();
                    if (!context.mounted) return;
                    final nextLabel = DailyHabitsService.feedbackModeLabel(
                      habits.state.value.feedbackMode,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('نمط العدّاد: $nextLabel'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              },
            ),
            IconButton(
              tooltip: 'إعادة العداد',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _resetAll,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        allDone
                            ? 'أتممت جميع الأذكار بحمد الله ✓'
                            : 'الإنجاز: $completedCount / ${widget.category.items.length}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: allDone ? AppColorManager.success : primary,
                        ),
                      ),
                      Text(
                        'اضغط على الذكر للعد',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: LinearProgressIndicator(
                      value: widget.category.items.isEmpty
                          ? 0
                          : completedCount / widget.category.items.length,
                      minHeight: 6.h,
                      backgroundColor: primary.withOpacity(0.14),
                      color: allDone ? AppColorManager.success : primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: widget.category.items.length,
                separatorBuilder: (_, _) => SizedBox(height: 14.h),
                itemBuilder: (context, index) {
                  final item = widget.category.items[index];
                  final remaining = _remainingCounts[index];
                  final isDone = remaining == 0;

                  return InkWell(
                    onTap: () => _decrement(index),
                    borderRadius: BorderRadius.circular(18.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.all(18.w),
                      decoration: BoxDecoration(
                        color: isDone
                            ? AppColorManager.success.withOpacity(0.08)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: isDone
                              ? AppColorManager.success.withOpacity(0.42)
                              : primary.withOpacity(0.18),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            item.text,
                            textAlign: TextAlign.justify,
                            style: GoogleFonts.amiri(
                              fontSize: 21.sp,
                              height: 1.85,
                            ),
                          ),
                          SizedBox(height: 10.h),
                          Row(
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 13.sp,
                                color: Colors.grey.shade600,
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Text(
                                  'المصدر: حصن المسلم — من أذكار الكتاب والسنة',
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? AppColorManager.success
                                      : primary,
                                  borderRadius: BorderRadius.circular(24.r),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isDone
                                          ? Icons.check_rounded
                                          : Icons.touch_app_rounded,
                                      size: 16.sp,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      isDone
                                          ? 'تم بحمد الله'
                                          : 'المتبقي: $remaining / ${item.count}',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'نسخ',
                                icon: Icon(Icons.copy_rounded, size: 20.sp),
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: item.text),
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم نسخ الذكر'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                              ),
                              IconButton(
                                tooltip: 'مشاركة',
                                icon: Icon(Icons.share_rounded, size: 20.sp),
                                onPressed: () async {
                                  await SharePlus.instance.share(
                                    ShareParams(text: item.text),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
