import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/khatma_service.dart';
import 'package:mohtadon/core/services/quran_database_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/quran/data/models/khatma_plan_model.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_mushaf_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KhatmaScreen extends StatelessWidget {
  const KhatmaScreen({super.key, this.initialType = KhatmaType.tilawah});

  final KhatmaType initialType;

  static const String _khatmDuaa =
      'اللَّهُمَّ ارْحَمْنِي بِالقُرْآنِ وَاجْعَلْهُ لِي إِمَاماً وَنُوراً وَهُدًى وَرَحْمَةً، اللَّهُمَّ ذَكِّرْنِي مِنْهُ مَا نُسِّيتُ وَعَلِّمْنِي مِنْهُ مَا جَهِلْتُ وَارْزُقْنِي تِلاَوَتَهُ آنَاءَ اللَّيْلِ وَأَطْرَافَ النَّهَارِ وَاجْعَلْهُ لِي حُجَّةً يَا رَبَّ العَالَمِينَ.';

  void _showKhatmDuaaDialog(BuildContext context) {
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialType.index,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('الختمات والورد اليومي'),
            actions: [
              IconButton(
                tooltip: 'دعاء ختم القرآن',
                icon: const Icon(Icons.volunteer_activism_outlined),
                onPressed: () => _showKhatmDuaaDialog(context),
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(text: 'تلاوة'),
                Tab(text: 'حفظ'),
                Tab(text: 'مراجعة'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [
              _KhatmaTabView(type: KhatmaType.tilawah),
              _KhatmaTabView(type: KhatmaType.hifz),
              _KhatmaTabView(type: KhatmaType.murajaah),
            ],
          ),
        ),
      ),
    );
  }
}

class _KhatmaTabView extends StatefulWidget {
  const _KhatmaTabView({required this.type});

  final KhatmaType type;

  @override
  State<_KhatmaTabView> createState() => _KhatmaTabViewState();
}

class _KhatmaTabViewState extends State<_KhatmaTabView> {
  bool _isEditing = false;
  late KhatmaUnit _selectedUnit;
  late int _selectedDailyTarget;
  int _selectedStartPosition = 1;
  bool _reminderEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    final current = di<KhatmaService>().planFor(widget.type);
    _selectedUnit = current.unit;
    _selectedDailyTarget = current.isActive
        ? current.dailyTarget
        : KhatmaPlanModel.defaultDailyTarget(widget.type, current.unit);
    _selectedStartPosition = current.startPosition;
    _reminderEnabled = current.reminderEnabled;
    _reminderTime = TimeOfDay(
      hour: current.reminderHour,
      minute: current.reminderMinute,
    );
    unawaited(_syncInitialStartPage());
  }

  Future<void> _syncInitialStartPage() async {
    final service = di<KhatmaService>();
    await service.init();
    final current = service.planFor(widget.type);
    if (!current.isActive &&
        widget.type == KhatmaType.tilawah &&
        _selectedUnit == KhatmaUnit.pages) {
      final prefs = await SharedPreferences.getInstance();
      final lastPage = prefs.getInt(AppConstants.prefLastQuranPage) ?? 1;
      if (mounted) {
        setState(
          () => _selectedStartPosition = lastPage.clamp(
            1,
            AppConstants.totalQuranPages,
          ),
        );
      }
    }
  }

  void _onUnitChanged(KhatmaUnit newUnit) {
    setState(() {
      _selectedUnit = newUnit;
      _selectedDailyTarget = KhatmaPlanModel.defaultDailyTarget(
        widget.type,
        newUnit,
      );
      _selectedStartPosition = 1;
    });
  }

  int _sliderMax(KhatmaUnit unit) {
    return switch (unit) {
      KhatmaUnit.pages => 60,
      KhatmaUnit.ayat => 200,
      KhatmaUnit.rub => 24,
    };
  }

  List<({String title, String subtitle, int amount})> _presetsFor(
    KhatmaType type,
    KhatmaUnit unit,
  ) {
    return switch ((type, unit)) {
      (KhatmaType.tilawah, KhatmaUnit.pages) => [
        (title: 'ختمة في شهر', subtitle: '20 صفحة يومياً (جزء)', amount: 20),
        (title: 'ختمة في شهرين', subtitle: '10 صفحات يومياً', amount: 10),
        (title: 'ختمة في 15 يوماً', subtitle: '40 صفحة يومياً', amount: 40),
        (title: 'ورد خفيف يومي', subtitle: '4 صفحات يومياً', amount: 4),
      ],
      (KhatmaType.tilawah, KhatmaUnit.rub) => [
        (title: 'جزء يومياً', subtitle: '8 أرباع (ختمة في شهر)', amount: 8),
        (title: 'نصف جزء يومياً', subtitle: '4 أرباع (شهرين)', amount: 4),
        (title: 'ربعان يومياً', subtitle: '4 شهور تقريباً', amount: 2),
        (title: 'ربع واحد يومياً', subtitle: 'وتيرة هادئة وثابتة', amount: 1),
      ],
      (KhatmaType.tilawah, KhatmaUnit.ayat) => [
        (title: '200 آية يومياً', subtitle: 'ختمة في شهر تقريباً', amount: 200),
        (title: '100 آية يومياً', subtitle: 'ختمة في شهرين', amount: 100),
        (title: '50 آية يومياً', subtitle: '4 شهور تقريباً', amount: 50),
        (title: '20 آية يومياً', subtitle: 'ورد خفيف منتظم', amount: 20),
      ],
      (KhatmaType.hifz, KhatmaUnit.ayat) => [
        (title: '3 آيات يومياً', subtitle: 'حفظ متقن وهادئ', amount: 3),
        (title: '5 آيات يومياً', subtitle: 'الوتيرة الأكثر ثباتاً', amount: 5),
        (title: '10 آيات يومياً', subtitle: 'حفظ متوسط سريع', amount: 10),
        (
          title: '15 آية يومياً',
          subtitle: 'حفظ مكثّف (وجه تقريباً)',
          amount: 15,
        ),
      ],
      (KhatmaType.hifz, KhatmaUnit.pages) => [
        (
          title: 'صفحة يومياً',
          subtitle: 'ختم الحفظ في أقل من سنتين',
          amount: 1,
        ),
        (title: 'صفحتان يومياً', subtitle: 'ختم الحفظ في 10 شهور', amount: 2),
        (title: '3 صفحات يومياً', subtitle: 'حفظ مكثّف', amount: 3),
        (title: '5 صفحات يومياً', subtitle: 'معسكر حفظ', amount: 5),
      ],
      (KhatmaType.hifz, KhatmaUnit.rub) => [
        (title: 'ربع واحد يومياً', subtitle: 'حفظ ثابت ومتين', amount: 1),
        (title: 'ربعان يومياً', subtitle: 'نصف حزب يومياً', amount: 2),
        (title: '4 أرباع يومياً', subtitle: 'حزب كامل يومياً', amount: 4),
        (title: '8 أرباع يومياً', subtitle: 'جزء كامل يومياً', amount: 8),
      ],
      (KhatmaType.murajaah, KhatmaUnit.rub) => [
        (title: 'ربعان يومياً', subtitle: 'مراجعة هادئة', amount: 2),
        (title: '4 أرباع يومياً', subtitle: 'نصف جزء يومياً', amount: 4),
        (title: '8 أرباع يومياً', subtitle: 'جزء كامل يومياً', amount: 8),
        (title: '16 ربعاً يومياً', subtitle: 'جزآن يومياً', amount: 16),
      ],
      (KhatmaType.murajaah, KhatmaUnit.pages) => [
        (title: '5 صفحات يومياً', subtitle: 'مراجعة منتظمة', amount: 5),
        (title: '10 صفحات يومياً', subtitle: 'نصف جزء يومياً', amount: 10),
        (title: '20 صفحة يومياً', subtitle: 'جزء يومياً', amount: 20),
        (title: '40 صفحة يومياً', subtitle: 'جزآن يومياً', amount: 40),
      ],
      (KhatmaType.murajaah, KhatmaUnit.ayat) => [
        (title: '30 آية يومياً', subtitle: 'مراجعة سريعة', amount: 30),
        (title: '50 آية يومياً', subtitle: 'مراجعة متوسطة', amount: 50),
        (title: '100 آية يومياً', subtitle: 'مراجعة قوية', amount: 100),
        (title: '200 آية يومياً', subtitle: 'مراجعة جزء تقريباً', amount: 200),
      ],
    };
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && mounted) {
      setState(() => _reminderTime = picked);
      final service = di<KhatmaService>();
      final current = service.planFor(widget.type);
      if (current.isActive && !_isEditing) {
        await service.updateReminder(
          type: widget.type,
          enabled: current.reminderEnabled,
          hour: picked.hour,
          minute: picked.minute,
        );
      }
    }
  }

  Future<void> _startPlan() async {
    await di<KhatmaService>().startNewPlan(
      type: widget.type,
      unit: _selectedUnit,
      dailyPagesTarget: _selectedDailyTarget,
      startPage: _selectedStartPosition,
      reminderEnabled: _reminderEnabled,
      reminderHour: _reminderTime.hour,
      reminderMinute: _reminderTime.minute,
    );
    if (!mounted) return;
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColorManager.success,
        content: Text(
          'تم بدء ${KhatmaPlanModel.typeLabel(widget.type)} بنجاح! تقبّل الله منك',
        ),
      ),
    );
  }

  Future<void> _openInMushaf(KhatmaPlanModel plan) async {
    var targetPage = plan.estimatedMushafPage;
    if (plan.unit == KhatmaUnit.ayat) {
      targetPage = await di<QuranDatabaseService>().getPageForAyaId(
        plan.currentPosition,
      );
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuranMushafScreen(
          initialPage: targetPage,
          isWirdMode: true,
          wirdType: plan.type,
        ),
      ),
    );
  }

  String _formatTimeOfDay(int hour, int minute) {
    final dt = DateTime(2026, 1, 1, hour, minute);
    return DateFormat('hh:mm a', 'ar').format(dt);
  }

  Color _typeAccent(KhatmaType type) {
    return switch (type) {
      KhatmaType.tilawah => AppColorManager.primary,
      KhatmaType.hifz => AppColorManager.hadithAccent,
      KhatmaType.murajaah => AppColorManager.tafseerAccent,
    };
  }

  IconData _typeIcon(KhatmaType type) {
    return switch (type) {
      KhatmaType.tilawah => Icons.auto_stories_rounded,
      KhatmaType.hifz => Icons.psychology_alt_rounded,
      KhatmaType.murajaah => Icons.replay_circle_filled_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final service = di<KhatmaService>();
    return ValueListenableBuilder<Map<KhatmaType, KhatmaPlanModel>>(
      valueListenable: service.plans,
      builder: (context, plansMap, _) {
        final plan =
            plansMap[widget.type] ?? KhatmaPlanModel(type: widget.type);
        final showSetup = !plan.isActive || _isEditing;
        return showSetup
            ? _buildSetupBody(context, plan)
            : _buildActiveDashboard(context, plan, service);
      },
    );
  }

  Widget _buildSetupBody(BuildContext context, KhatmaPlanModel existingPlan) {
    final accent = _typeAccent(widget.type);
    final maxTotal = KhatmaPlanModel.maxTotalForUnit(_selectedUnit);
    final remaining = (maxTotal - _selectedStartPosition + 1).clamp(
      1,
      maxTotal,
    );
    final estimatedDays = (remaining / _selectedDailyTarget).ceil();
    final finishDate = DateTime.now().add(Duration(days: estimatedDays));
    final sliderMax = _sliderMax(_selectedUnit);
    final presets = _presetsFor(widget.type, _selectedUnit);
    final unitName = KhatmaPlanModel.unitSingular(_selectedUnit);

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withOpacity(0.78)],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              children: [
                Icon(_typeIcon(widget.type), color: Colors.white, size: 32.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'إعداد ${KhatmaPlanModel.typeLabel(widget.type)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'اختر نظام الورد المناسب لك (بالصفحات أو بالآيات أو بالأرباع)',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18.h),

          // Unit Selector (Pages / Ayat / Rub)
          Text(
            'نظام الورد اليومي',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _UnitChoiceTile(
                  label: 'بالصفحات',
                  sub: '604 صفحة',
                  selected: _selectedUnit == KhatmaUnit.pages,
                  accent: accent,
                  onTap: () => _onUnitChanged(KhatmaUnit.pages),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _UnitChoiceTile(
                  label: 'بالآيات',
                  sub: '6236 آية',
                  selected: _selectedUnit == KhatmaUnit.ayat,
                  accent: accent,
                  onTap: () => _onUnitChanged(KhatmaUnit.ayat),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _UnitChoiceTile(
                  label: 'بالأرباع',
                  sub: '240 ربعاً',
                  selected: _selectedUnit == KhatmaUnit.rub,
                  accent: accent,
                  onTap: () => _onUnitChanged(KhatmaUnit.rub),
                ),
              ),
            ],
          ),
          SizedBox(height: 18.h),

          // Presets
          Text(
            'خطط مقترحة',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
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
              final selected = _selectedDailyTarget == preset.amount;
              return InkWell(
                onTap: () =>
                    setState(() => _selectedDailyTarget = preset.amount),
                borderRadius: BorderRadius.circular(14.r),
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: selected
                        ? accent.withOpacity(0.14)
                        : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: selected ? accent : accent.withOpacity(0.18),
                      width: selected ? 1.8 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.sp,
                          color: selected ? accent : null,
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
          SizedBox(height: 18.h),

          // Custom Slider
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: accent.withOpacity(0.18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'الورد اليومي المخصص',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        '${KhatmaPlanModel.formatUnitCount(_selectedDailyTarget, _selectedUnit)} / يوم',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _selectedDailyTarget.toDouble().clamp(
                    1,
                    sliderMax.toDouble(),
                  ),
                  min: 1,
                  max: sliderMax.toDouble(),
                  divisions: sliderMax - 1,
                  activeColor: accent,
                  onChanged: (v) =>
                      setState(() => _selectedDailyTarget = v.round()),
                ),
                Text(
                  'المدة المتوقعة: $estimatedDays يوماً (تنتهي في ${DateFormat('d MMMM y', 'ar').format(finishDate)})',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Start Position Picker
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: accent.withOpacity(0.16)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'البدء من $unitName رقم',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      color: accent,
                      onPressed: _selectedStartPosition > 1
                          ? () => setState(() => _selectedStartPosition--)
                          : null,
                    ),
                    Text(
                      '$_selectedStartPosition',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      color: accent,
                      onPressed: _selectedStartPosition < maxTotal
                          ? () => setState(() => _selectedStartPosition++)
                          : null,
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _selectedStartPosition = 1),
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
              border: Border.all(color: accent.withOpacity(0.16)),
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
                  activeThumbColor: accent,
                  onChanged: (v) => setState(() => _reminderEnabled = v),
                ),
                if (_reminderEnabled)
                  ListTile(
                    leading: Icon(Icons.access_time_rounded, color: accent),
                    title: const Text('تغيير وقت التذكير'),
                    trailing: Text(
                      _formatTimeOfDay(
                        _reminderTime.hour,
                        _reminderTime.minute,
                      ),
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: _pickReminderTime,
                  ),
              ],
            ),
          ),
          SizedBox(height: 20.h),

          SizedBox(
            height: 52.h,
            child: ElevatedButton.icon(
              onPressed: _startPlan,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                existingPlan.isActive
                    ? 'حفظ وبدء الخطة الجديدة'
                    : 'ابدأ ${KhatmaPlanModel.typeLabel(widget.type)} الآن',
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (existingPlan.isActive) ...[
            SizedBox(height: 8.h),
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
    final accent = _typeAccent(plan.type);
    final unitSingular = KhatmaPlanModel.unitSingular(plan.unit);
    final unitPlural = KhatmaPlanModel.unitPlural(plan.unit);
    final finishDate = DateTime.now().add(
      Duration(days: plan.estimatedRemainingDays),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hero Card
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withOpacity(0.8)],
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
              ),
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 84.w,
                  height: 84.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 84.w,
                        height: 84.w,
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
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${KhatmaPlanModel.typeLabel(plan.type)} (بال$unitPlural)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        '${plan.completedUnitsCount} / ${plan.totalPagesToRead} $unitSingular • الجزء ${plan.currentJuz}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.92),
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        plan.isKhatmaCompleted
                            ? 'تمت الختمة بحمد الله! (الإجمالي: ${plan.completedKhatmasCount})'
                            : 'الختم المتوقع: ${DateFormat('d MMMM y', 'ar').format(finishDate)}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Streak & Completed Stats
          Row(
            children: [
              Expanded(
                child: _StatBox(
                  icon: Icons.local_fire_department_rounded,
                  color: AppColorManager.accentOrange,
                  value: '${plan.streakDays} يوم',
                  label: 'السلسلة المتواصلة',
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _StatBox(
                  icon: Icons.workspace_premium_rounded,
                  color: AppColorManager.success,
                  value: '${plan.completedKhatmasCount}',
                  label: 'الختمات المكتملة',
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Today's Wird Card
          Container(
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: plan.isTodayWirdCompleted
                    ? AppColorManager.success.withOpacity(0.5)
                    : accent.withOpacity(0.24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'ورد اليوم (${KhatmaPlanModel.typeShortLabel(plan.type)})',
                      style: TextStyle(
                        fontSize: 16.sp,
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
                                    : accent)
                                .withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        plan.isTodayWirdCompleted
                            ? 'تم بحمد الله ✓'
                            : '${plan.todayReadCount} / ${plan.dailyTarget} $unitSingular',
                        style: TextStyle(
                          color: plan.isTodayWirdCompleted
                              ? AppColorManager.success
                              : accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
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
                    backgroundColor: accent.withOpacity(0.14),
                    color: plan.isTodayWirdCompleted
                        ? AppColorManager.success
                        : accent,
                  ),
                ),
                SizedBox(height: 10.h),
                Text(
                  plan.isTodayWirdCompleted
                      ? 'ما شاء الله! أتممت ورد اليوم. يمكنك مواصلة القراءة لزيادة الأجر.'
                      : 'المطلوب اليوم: من $unitSingular ${plan.currentPosition} إلى ${plan.todayEndPage}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: 14.h),
                SizedBox(
                  height: 48.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _openInMushaf(plan),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(
                      'افتح ورد اليوم في المصحف',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          unawaited(HapticFeedback.lightImpact());
                          final res = await service.advanceByUnits(
                            type: plan.type,
                            count: 1,
                          );
                          if (!context.mounted) return;
                          if (res.justCompletedTodayWird) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: AppColorManager.success,
                                content: Text('ما شاء الله! أتممت ورد اليوم ✓'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.add_task_rounded, size: 18),
                        label: Text('+1 $unitSingular'),
                      ),
                    ),
                    if (!plan.isTodayWirdCompleted) ...[
                      SizedBox(width: 8.w),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            unawaited(HapticFeedback.mediumImpact());
                            await service.completeTodayWird(type: plan.type);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: AppColorManager.success,
                                content: Text('تم تسجيل إتمام ورد اليوم ✓'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.done_all_rounded, size: 18),
                          label: const Text('إتمام ورد اليوم'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          // Reminder Card
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
              side: BorderSide(color: accent.withOpacity(0.15)),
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
                    color: accent,
                  ),
                  value: plan.reminderEnabled,
                  activeThumbColor: accent,
                  onChanged: (v) =>
                      service.updateReminder(type: plan.type, enabled: v),
                ),
                if (plan.reminderEnabled)
                  ListTile(
                    title: const Text('تعديل وقت التذكير'),
                    trailing: Icon(Icons.access_time_rounded, color: accent),
                    onTap: _pickReminderTime,
                  ),
              ],
            ),
          ),
          SizedBox(height: 14.h),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _isEditing = true),
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('تعديل الخطة'),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => service.resetPlan(type: plan.type),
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

class _UnitChoiceTile extends StatelessWidget {
  const _UnitChoiceTile({
    required this.label,
    required this.sub,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String sub;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: selected ? accent : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: selected ? accent : accent.withOpacity(0.24),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : null,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              sub,
              style: TextStyle(
                fontSize: 10.sp,
                color: selected
                    ? Colors.white.withOpacity(0.88)
                    : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15.sp,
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
