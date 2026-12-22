import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SebhaScreen extends StatefulWidget {
  const SebhaScreen({super.key});

  @override
  State<SebhaScreen> createState() => _SebhaScreenState();
}

class _SebhaScreenState extends State<SebhaScreen> {
  static const List<String> _phrases = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله العظيم',
    'اللهم صلِّ على نبينا محمد',
  ];

  int _selectedPhraseIndex = 0;
  int _counter = 0;
  int _totalCounter = 0;
  int _target = 33;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCounts());
  }

  Future<void> _loadCounts() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _counter = prefs.getInt(AppConstants.prefSebhaCount) ?? 0;
      _totalCounter = prefs.getInt(AppConstants.prefSebhaTotalCount) ?? 0;
    });
  }

  Future<void> _saveCounts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefSebhaCount, _counter);
    await prefs.setInt(AppConstants.prefSebhaTotalCount, _totalCounter);
  }

  void _increment() {
    unawaited(di<DailyHabitsService>().playTapFeedback());
    setState(() {
      _counter++;
      _totalCounter++;
      if (_counter == _target) {
        unawaited(HapticFeedback.mediumImpact());
      }
    });
    unawaited(_saveCounts());
  }

  IconData _feedbackIcon(TapFeedbackMode mode) {
    return switch (mode) {
      TapFeedbackMode.haptic => Icons.vibration_rounded,
      TapFeedbackMode.sound => Icons.volume_up_rounded,
      TapFeedbackMode.both => Icons.notifications_active_rounded,
      TapFeedbackMode.silent => Icons.volume_off_rounded,
    };
  }

  void _resetCurrent() {
    HapticFeedback.selectionClick();
    setState(() => _counter = 0);
    unawaited(_saveCounts());
  }

  void _resetAll() {
    HapticFeedback.selectionClick();
    setState(() {
      _counter = 0;
      _totalCounter = 0;
    });
    unawaited(_saveCounts());
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final cycleCount = _counter % _target;
    final progress = _counter == 0
        ? 0.0
        : (cycleCount == 0 ? 1.0 : cycleCount / _target);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('السبحة الإلكترونية'),
          actions: [
            ValueListenableBuilder<DailyHabitsState>(
              valueListenable: di<DailyHabitsService>().state,
              builder: (context, habitsState, _) {
                final label = DailyHabitsService.feedbackModeLabel(
                  habitsState.feedbackMode,
                );
                return IconButton(
                  tooltip: 'نمط العداد: $label',
                  icon: Icon(_feedbackIcon(habitsState.feedbackMode)),
                  onPressed: () async {
                    final habits = di<DailyHabitsService>();
                    await habits.cycleFeedbackMode();
                    if (!context.mounted) return;
                    final nextLabel = DailyHabitsService.feedbackModeLabel(
                      habits.state.value.feedbackMode,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('نمط السبحة: $nextLabel'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              },
            ),
            PopupMenuButton<int>(
              tooltip: 'الهدف',
              icon: const Icon(Icons.flag_outlined),
              onSelected: (val) => setState(() => _target = val),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 33, child: Text('الهدف: 33')),
                PopupMenuItem(value: 99, child: Text('الهدف: 99')),
                PopupMenuItem(value: 100, child: Text('الهدف: 100')),
              ],
            ),
            IconButton(
              tooltip: 'تصفير الكل',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _resetAll,
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              // Phrase Selector Chips
              SizedBox(
                height: 44.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _phrases.length,
                  separatorBuilder: (_, _) => SizedBox(width: 8.w),
                  itemBuilder: (context, index) {
                    final selected = index == _selectedPhraseIndex;
                    return ChoiceChip(
                      label: Text(_phrases[index]),
                      selected: selected,
                      selectedColor: primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : null,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedPhraseIndex = index;
                          _counter = 0;
                        });
                        unawaited(_saveCounts());
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                _phrases[_selectedPhraseIndex],
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'إجمالي التسبيحات: $_totalCounter',
                style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade600),
              ),
              const Spacer(),

              // Circular Tap Button
              GestureDetector(
                onTap: _increment,
                child: SizedBox(
                  width: 240.w,
                  height: 240.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 240.w,
                        height: 240.w,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10.w,
                          backgroundColor: primary.withOpacity(0.14),
                          color: primary,
                        ),
                      ),
                      Container(
                        width: 204.w,
                        height: 204.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [primary, primary.withOpacity(0.82)],
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withOpacity(0.32),
                              blurRadius: 24.r,
                              offset: Offset(0, 10.h),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$_counter',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 54.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'الهدف: $_target',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Reset Current Button
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: OutlinedButton.icon(
                  onPressed: _resetCurrent,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(
                    'إعادة الضبط',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    side: BorderSide(color: primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }
}
