import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/khatma_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/quran/data/models/khatma_plan_model.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_mushaf_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KhatmaScreen extends StatefulWidget {
  const KhatmaScreen({super.key});

  @override
  State<KhatmaScreen> createState() => _KhatmaScreenState();
}

class _KhatmaScreenState extends State<KhatmaScreen> {
  static const String _khatmDuaa =
      'اللَّهُمَّ ارْحَمْنِي بِالقُرْآنِ وَاجْعَلْهُ لِي إِمَاماً وَنُوراً وَهُدًى وَرَحْمَةً، اللَّهُمَّ ذَكِّرْنِي مِنْهُ مَا نُسِّيتُ وَعَلِّمْنِي مِنْهُ مَا جَهِلْتُ وَارْزُقْنِي تِلاَوَتَهُ آنَاءَ اللَّيْلِ وَأَطْرَافَ النَّهَارِ وَاجْعَلْهُ لِي حُجَّةً يَا رَبَّ العَالَمِينَ.';

  bool _isEditing = false;
  int _selectedDailyPages = 20;
  int _selectedStartPage = 1;
  bool _reminderEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    unawaited(_initDefaults());
  }

  Future<void> _initDefaults() async {
    final service = di<KhatmaService>();
    await service.init();
    final current = service.plan.value;
    final prefs = await SharedPreferences.getInstance();
    final lastPage = prefs.getInt(AppConstants.prefLastQuranPage) ?? 1;
    if (!mounted) return;
    setState(() {
      if (current.isActive) {
        _selectedDailyPages = current.dailyPagesTarget;
        _selectedStartPage = current.startPage;
        _reminderEnabled = current.reminderEnabled;
        _reminderTime = TimeOfDay(
          hour: current.reminderHour,
          minute: current.reminderMinute,
        );
      } else {
        _selectedStartPage = lastPage.clamp(1, AppConstants.totalQuranPages);
      }
    });
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && mounted) {
      setState(() => _reminderTime = picked);
      final service = di<KhatmaService>();
      if (service.plan.value.isActive && !_isEditing) {
        await service.updateReminder(
          enabled: service.plan.value.reminderEnabled,
          hour: picked.hour,
          minute: picked.minute,
        );
      }
    }
  }

  Future<void> _startPlan() async {
    final service = di<KhatmaService>();
    await service.startNewPlan(
      dailyPagesTarget: _selectedDailyPages,
      startPage: _selectedStartPage,
      reminderEnabled: _reminderEnabled,
      reminderHour: _reminderTime.hour,
      reminderMinute: _reminderTime.minute,
    );
    if (!mounted) return;
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم بدء خطة الختمة بنجاح! تقبّل الله منك'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openWirdInMushaf(KhatmaPlanModel plan) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            QuranMushafScreen(initialPage: plan.currentPage, isWirdMode: true),
      ),
    );
  }

  void _showKhatmDuaaDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('دعاء ختم القرآن الكريم'),
            content: SingleChildScrollView(
              child: Text(
                _khatmDuaa,
                textAlign: TextAlign.justify,
                style: GoogleFonts.amiri(fontSize: 21.sp, height: 1.9),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('آمين'),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatTimeOfDay(int hour, int minute) {
    final dt = DateTime(2026, 1, 1, hour, minute);
    return DateFormat('hh:mm a', 'ar').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final service = di<KhatmaService>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ValueListenableBuilder<KhatmaPlanModel>(
        valueListenable: service.plan,
        builder: (context, plan, _) {
          final showSetup = !plan.isActive || _isEditing;
          return Scaffold(
            appBar: AppBar(
              title: const Text('الورد اليومي والختمة'),
              actions: [
                if (plan.isActive && !_isEditing)
                  IconButton(
                    tooltip: 'تعديل الخطة',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => setState(() => _isEditing = true),
                  ),
                IconButton(
                  tooltip: 'دعاء ختم القرآن',
                  icon: const Icon(Icons.volunteer_activism_outlined),
                  onPressed: _showKhatmDuaaDialog,
                ),
              ],
            ),
            body: showSetup
                ? _buildSetupBody(context, plan)
                : _buildActiveDashboard(context, plan, service),
          );
        },
      ),
    );
  }

  Widget _buildSetupBody(BuildContext context, KhatmaPlanModel existingPlan) {
    final primary = Theme.of(context).primaryColor;
    final remainingFromStart =
        AppConstants.totalQuranPages - _selectedStartPage + 1;
    final estimatedDays = (remainingFromStart / _selectedDailyPages).ceil();
    final pagesPerPrayer = (_selectedDailyPages / 5).ceil();
    final finishDate = DateTime.now().add(Duration(days: estimatedDays));

    final presets = [
      (title: 'ختمة في شهر', subtitle: '20 صفحة يومياً (جزء)', pages: 20),
      (
        title: 'ختمة في شهرين',
        subtitle: '10 صفحات يومياً (نصف جزء)',
        pages: 10,
      ),
      (title: 'ختمة في 15 يوماً', subtitle: '40 صفحة يومياً (جزآن)', pages: 40),
      (title: 'ورد خفيف يومي', subtitle: '4 صفحات يومياً (ثمن جزء)', pages: 4),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColorManager.primary, AppColorManager.primaryDark],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_stories_rounded,
                      color: Colors.white,
                      size: 28.sp,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'صمّم وردك القرآني اليومي',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'أحبُّ الأعمال إلى الله أدومها وإن قلّ — اختر وتيرة تناسب يومك وتابعها مباشرة من المصحف.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13.sp,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 22.h),

          Text(
            'خطط سريعة',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10.w,
              mainAxisSpacing: 10.h,
              childAspectRatio: 1.75,
            ),
            itemCount: presets.length,
            itemBuilder: (context, index) {
              final preset = presets[index];
              final selected = _selectedDailyPages == preset.pages;
              return InkWell(
                onTap: () => setState(() => _selectedDailyPages = preset.pages),
                borderRadius: BorderRadius.circular(14.r),
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: selected
                        ? primary.withOpacity(0.14)
                        : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: selected ? primary : primary.withOpacity(0.18),
                      width: selected ? 1.8 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                          color: selected ? primary : null,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        preset.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 20.h),

          // Custom Daily Pages Slider
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: primary.withOpacity(0.16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'عدد الصفحات يومياً',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        '$_selectedDailyPages صفحة / يوم',
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _selectedDailyPages.toDouble().clamp(1, 60),
                  min: 1,
                  max: 60,
                  divisions: 59,
                  activeColor: primary,
                  onChanged: (v) =>
                      setState(() => _selectedDailyPages = v.round()),
                ),
                Text(
                  '≈ $pagesPerPrayer صفحات بعد كل صلاة • مدة الختمة: $estimatedDays يوماً (تنتهي في ${DateFormat('d MMMM y', 'ar').format(finishDate)})',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Start Page Selector
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: primary.withOpacity(0.16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'البدء من صفحة',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      color: primary,
                      onPressed: _selectedStartPage > 1
                          ? () => setState(() => _selectedStartPage--)
                          : null,
                    ),
                    Text(
                      '$_selectedStartPage',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      color: primary,
                      onPressed:
                          _selectedStartPage < AppConstants.totalQuranPages
                          ? () => setState(() => _selectedStartPage++)
                          : null,
                    ),
                    TextButton(
                      onPressed: () => setState(() => _selectedStartPage = 1),
                      child: const Text('البداية'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Daily Reminder Toggle
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: primary.withOpacity(0.16)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('تذكير يومي بالورد'),
                  subtitle: Text(
                    _reminderEnabled
                        ? 'الساعة ${_formatTimeOfDay(_reminderTime.hour, _reminderTime.minute)}'
                        : 'إشعار لطيف لتذكيرك بوردك اليومي',
                  ),
                  value: _reminderEnabled,
                  activeThumbColor: primary,
                  onChanged: (v) => setState(() => _reminderEnabled = v),
                ),
                if (_reminderEnabled)
                  ListTile(
                    leading: Icon(Icons.access_time_rounded, color: primary),
                    title: const Text('تغيير وقت التذكير'),
                    trailing: Text(
                      _formatTimeOfDay(
                        _reminderTime.hour,
                        _reminderTime.minute,
                      ),
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: _pickReminderTime,
                  ),
              ],
            ),
          ),
          SizedBox(height: 24.h),

          SizedBox(
            height: 54.h,
            child: ElevatedButton.icon(
              onPressed: _startPlan,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                existingPlan.isActive
                    ? 'حفظ وبدء الخطة الجديدة'
                    : 'ابدأ الختمة الآن',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ),
          ),
          if (existingPlan.isActive) ...[
            SizedBox(height: 10.h),
            TextButton(
              onPressed: () => setState(() => _isEditing = false),
              child: const Text('إلغاء'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveDashboard(
    BuildContext context,
    KhatmaPlanModel plan,
    KhatmaService service,
  ) {
    final primary = Theme.of(context).primaryColor;
    final finishDate = DateTime.now().add(
      Duration(days: plan.estimatedRemainingDays),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Overall Progress Hero Card
          Container(
            padding: EdgeInsets.all(22.w),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColorManager.primary, AppColorManager.primaryDark],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
              borderRadius: BorderRadius.circular(22.r),
              boxShadow: [
                BoxShadow(
                  color: AppColorManager.primary.withOpacity(0.28),
                  blurRadius: 18.r,
                  offset: Offset(0, 8.h),
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 86.w,
                  height: 86.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 86.w,
                        height: 86.w,
                        child: CircularProgressIndicator(
                          value: plan.overallProgress,
                          strokeWidth: 7.w,
                          backgroundColor: Colors.white.withOpacity(0.22),
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${(plan.overallProgress * 100).round()}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 18.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.isKhatmaCompleted
                            ? 'تقبّل الله ختمتك!'
                            : 'تقدم الختمة الحالية',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        '${plan.completedPagesCount} / ${plan.totalPagesToRead} صفحة • الجزء ${plan.currentJuz}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.92),
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        plan.isKhatmaCompleted
                            ? 'عدد الختمات المكتملة: ${plan.completedKhatmasCount}'
                            : 'الختم المتوقع: ${DateFormat('d MMMM y', 'ar').format(finishDate)}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.84),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Streak & Completed Khatmas Stats Row
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: AppColorManager.accentOrange,
                  value: '${plan.streakDays} يوم',
                  label: 'السلسلة المتواصلة',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _StatTile(
                  icon: Icons.workspace_premium_rounded,
                  iconColor: AppColorManager.success,
                  value: '${plan.completedKhatmasCount}',
                  label: 'الختمات المكتملة',
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),

          // Today's Wird Card
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: plan.isTodayWirdCompleted
                    ? AppColorManager.success.withOpacity(0.5)
                    : primary.withOpacity(0.22),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ورد اليوم',
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (plan.isTodayWirdCompleted
                                    ? AppColorManager.success
                                    : primary)
                                .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        plan.isTodayWirdCompleted
                            ? 'تم بحمد الله ✓'
                            : '${plan.todayReadCount} / ${plan.dailyPagesTarget} صفحة',
                        style: TextStyle(
                          color: plan.isTodayWirdCompleted
                              ? AppColorManager.success
                              : primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: LinearProgressIndicator(
                    value: plan.todayProgress,
                    minHeight: 8.h,
                    backgroundColor: primary.withOpacity(0.14),
                    color: plan.isTodayWirdCompleted
                        ? AppColorManager.success
                        : primary,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  plan.isTodayWirdCompleted
                      ? 'ما شاء الله! أتممت وردك اليومي. يمكنك مواصلة القراءة لزيادة الأجر.'
                      : 'نطاق ورد اليوم: من صفحة ${plan.currentPage} إلى صفحة ${plan.todayEndPage} (≈ ${plan.pagesPerPrayer} صفحات بعد كل صلاة)',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  height: 50.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _openWirdInMushaf(plan),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(
                      plan.isTodayWirdCompleted
                          ? 'مواصلة القراءة في المصحف'
                          : 'اقرأ ورد اليوم في المصحف (ص ${plan.currentPage})',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                  ),
                ),
                if (!plan.isTodayWirdCompleted) ...[
                  SizedBox(height: 8.h),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final res = await service.completeTodayWird();
                      if (!context.mounted) return;
                      if (res.justCompletedKhatma) {
                        _showKhatmDuaaDialog();
                      } else if (res.justCompletedTodayWird) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'ما شاء الله! تم تسجيل إتمام ورد اليوم',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.done_all_rounded, size: 18),
                    label: const Text('قرأته من المصحف الورقي (تحديد كمكتمل)'),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Reminder Control Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
              side: BorderSide(color: primary.withOpacity(0.15)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('تذكير يومي بالورد'),
                  subtitle: Text(
                    'الساعة ${_formatTimeOfDay(plan.reminderHour, plan.reminderMinute)}',
                  ),
                  secondary: Icon(
                    Icons.notifications_active_outlined,
                    color: primary,
                  ),
                  value: plan.reminderEnabled,
                  activeThumbColor: primary,
                  onChanged: (v) => service.updateReminder(enabled: v),
                ),
                if (plan.reminderEnabled)
                  ListTile(
                    title: const Text('تعديل وقت التذكير'),
                    trailing: Icon(Icons.access_time_rounded, color: primary),
                    onTap: _pickReminderTime,
                  ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          // Reset / Start Fresh Plan
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _isEditing = true),
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('تغيير الخطة'),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: AlertDialog(
                          title: const Text('إنهاء الخطة الحالية؟'),
                          content: const Text(
                            'سيتم إيقاف الخطة الحالية مع الاحتفاظ بعدد الختمات المكتملة والسلسلة.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('إلغاء'),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('تأكيد'),
                            ),
                          ],
                        ),
                      ),
                    );
                    if (confirm == true) {
                      await service.resetPlan();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColorManager.error,
                  ),
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('إيقاف الخطة'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: iconColor.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 22.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
