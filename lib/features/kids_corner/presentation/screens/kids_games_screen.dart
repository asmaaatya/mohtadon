import 'dart:async';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/kids_corner/data/kids_content_data.dart';
import 'package:mohtadon/features/kids_corner/data/models/kids_models.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_celebration_widget.dart';

class KidsGamesScreen extends StatelessWidget {
  const KidsGamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(title: const Text('ألعاب حلوة بتعلّم 🧩')),
        body: ListView(
          padding: EdgeInsets.all(18.w),
          children: [
            _GameMenuCard(
              emoji: '🛏️',
              title: 'وصّل الموقف بالذكر المناسب',
              subtitle: 'شوف الصورة واختار الذكر الصح لها!',
              color: const Color(0xFF148BA1),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _MatchZekrGameScreen(),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            _GameMenuCard(
              emoji: '💧',
              title: 'رتّب خطوات الوضوء',
              subtitle: 'اضغط على خطوات الوضوء بالترتيب الصحيح من 1 لـ 6!',
              color: const Color(0xFF39A978),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _WuduOrderGameScreen(),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            _GameMenuCard(
              emoji: '✨',
              title: 'احزر اسم الله الحسنى',
              subtitle: 'اقرأ الموقف من حياتنا واعرف أي اسم من أسماء الله!',
              color: const Color(0xFFE68A3E),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _AllahNamesGameScreen(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameMenuCard extends StatelessWidget {
  const _GameMenuCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22.r),
      child: Container(
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: color.withOpacity(0.32), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 12.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 62.w,
              height: 62.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Text(emoji, style: TextStyle(fontSize: 32.sp)),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColorManager.deepTealText,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.play_arrow_rounded, color: color, size: 30.sp),
          ],
        ),
      ),
    );
  }
}

/// Game 1: Match Situation Emoji to Zekr
class _MatchZekrGameScreen extends StatefulWidget {
  const _MatchZekrGameScreen();

  @override
  State<_MatchZekrGameScreen> createState() => _MatchZekrGameScreenState();
}

class _MatchZekrGameScreenState extends State<_MatchZekrGameScreen> {
  int _index = 0;
  String? _gentleHint;
  bool _answeredCorrect = false;
  bool _won = false;

  Future<void> _pickOption(String option) async {
    final question = KidsContentData.matchQuestions[_index];
    if (option == question.correctZekr) {
      unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _answeredCorrect = true;
        _gentleHint = 'برافو يا بطل! إجابة رائعة ⭐';
      });
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      if (_index < KidsContentData.matchQuestions.length - 1) {
        setState(() {
          _index++;
          _answeredCorrect = false;
          _gentleHint = null;
        });
      } else {
        await di<KidsCornerService>().rewardGameWin(
          gameName: 'توصيل الموقف بالذكر',
        );
        if (mounted) setState(() => _won = true);
      }
    } else {
      unawaited(HapticFeedback.lightImpact());
      setState(() {
        _gentleHint = 'قرّبت يا بطل! جرّب اختيار تاني 💛';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF148BA1);
    final q = KidsContentData.matchQuestions[_index];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: color,
          title: const Text('وصّل الموقف بالذكر'),
        ),
        body: _won
            ? _GameWinView(
                title: 'رائع! وصّلت كل الأذكار صح ⭐',
                color: color,
                onBack: () => Navigator.pop(context),
              )
            : Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'السؤال ${_index + 1} من ${KidsContentData.matchQuestions.length}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(color: color.withOpacity(0.28)),
                      ),
                      child: Column(
                        children: [
                          Text(q.emoji, style: TextStyle(fontSize: 64.sp)),
                          SizedBox(height: 10.h),
                          Text(
                            q.situation,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColorManager.deepTealText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    ...q.options.map((opt) {
                      final isCorrectPicked =
                          _answeredCorrect && opt == q.correctZekr;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ElevatedButton(
                          onPressed: _answeredCorrect
                              ? null
                              : () => _pickOption(opt),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isCorrectPicked
                                ? AppColorManager.success
                                : Colors.white,
                            foregroundColor: isCorrectPicked
                                ? Colors.white
                                : AppColorManager.deepTealText,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 16.h,
                            ),
                            side: BorderSide(
                              color: isCorrectPicked
                                  ? AppColorManager.success
                                  : color.withOpacity(0.35),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          child: Text(
                            opt,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.amiri(
                              fontSize: 21.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                    if (_gentleHint != null) ...[
                      SizedBox(height: 8.h),
                      Text(
                        _gentleHint!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: _answeredCorrect
                              ? AppColorManager.success
                              : Colors.amber.shade900,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

/// Game 2: Order Wudu Steps 1 -> 6
class _WuduOrderGameScreen extends StatefulWidget {
  const _WuduOrderGameScreen();

  @override
  State<_WuduOrderGameScreen> createState() => _WuduOrderGameScreenState();
}

class _WuduOrderGameScreenState extends State<_WuduOrderGameScreen> {
  late List<KidsWuduStep> _shuffled;
  final List<int> _completedOrders = [];
  String? _hint;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _shuffled = List<KidsWuduStep>.from(KidsContentData.wuduSteps)..shuffle();
  }

  Future<void> _tapStep(KidsWuduStep step) async {
    final expected = _completedOrders.length + 1;
    if (step.order == expected) {
      unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _completedOrders.add(step.order);
        _hint = 'ممتاز! الخطوة رقم ${step.order} صح ⭐';
      });
      if (_completedOrders.length == KidsContentData.wuduSteps.length) {
        await di<KidsCornerService>().rewardGameWin(
          gameName: 'ترتيب خطوات الوضوء',
        );
        if (mounted) setState(() => _won = true);
      }
    } else {
      unawaited(HapticFeedback.lightImpact());
      setState(() {
        _hint = 'فكّر معايا: إيه الخطوة رقم $expected في الوضوء؟ 💛';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF39A978);
    final nextOrder = _completedOrders.length + 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: color,
          title: const Text('رتّب خطوات الوضوء 💧'),
        ),
        body: _won
            ? _GameWinView(
                title: 'بطل! رتّبت كل خطوات الوضوء صح 💧⭐',
                color: color,
                onBack: () => Navigator.pop(context),
              )
            : Padding(
                padding: EdgeInsets.all(18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        'اضغط على الخطوة رقم $nextOrder بالترتيب (أتممت ${_completedOrders.length} / 6)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                    if (_hint != null) ...[
                      SizedBox(height: 8.h),
                      Text(
                        _hint!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ],
                    SizedBox(height: 14.h),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _shuffled.length,
                        separatorBuilder: (_, _) => SizedBox(height: 10.h),
                        itemBuilder: (context, index) {
                          final step = _shuffled[index];
                          final done = _completedOrders.contains(step.order);
                          return InkWell(
                            onTap: done ? null : () => _tapStep(step),
                            borderRadius: BorderRadius.circular(16.r),
                            child: Container(
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: done
                                    ? AppColorManager.success.withOpacity(0.12)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: done
                                      ? AppColorManager.success
                                      : color.withOpacity(0.3),
                                  width: done ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    step.emoji,
                                    style: TextStyle(fontSize: 28.sp),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      step.title,
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColorManager.deepTealText,
                                      ),
                                    ),
                                  ),
                                  if (done)
                                    CircleAvatar(
                                      radius: 15.r,
                                      backgroundColor: AppColorManager.success,
                                      foregroundColor: Colors.white,
                                      child: Text('${step.order}'),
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
      ),
    );
  }
}

/// Game 3: Guess the Name of Allah from Child-Friendly Examples
class _AllahNamesGameScreen extends StatefulWidget {
  const _AllahNamesGameScreen();

  @override
  State<_AllahNamesGameScreen> createState() => _AllahNamesGameScreenState();
}

class _AllahNamesGameScreenState extends State<_AllahNamesGameScreen> {
  int _index = 0;
  bool _solved = false;
  String? _hint;
  bool _won = false;

  void _pick(String name) {
    final q = KidsContentData.allahNamesQuestions[_index];
    if (name == q.correctName) {
      unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _solved = true;
        _hint = q.explanation;
      });
    } else {
      unawaited(HapticFeedback.lightImpact());
      setState(() => _hint = 'قرّبت يا بطل! جرّب اسم تاني 💛');
    }
  }

  Future<void> _next() async {
    if (_index < KidsContentData.allahNamesQuestions.length - 1) {
      setState(() {
        _index++;
        _solved = false;
        _hint = null;
      });
    } else {
      await di<KidsCornerService>().rewardGameWin(
        gameName: 'احزر اسم الله الحسنى',
      );
      if (mounted) setState(() => _won = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFE68A3E);
    final q = KidsContentData.allahNamesQuestions[_index];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: color,
          title: const Text('احزر اسم الله الحسنى ✨'),
        ),
        body: _won
            ? _GameWinView(
                title: 'ما شاء الله! تعرّفت على أسماء الله الجميلة ✨⭐',
                color: color,
                onBack: () => Navigator.pop(context),
              )
            : SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'السؤال ${_index + 1} من ${KidsContentData.allahNamesQuestions.length}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      padding: EdgeInsets.all(22.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(color: color.withOpacity(0.32)),
                      ),
                      child: Column(
                        children: [
                          Text(q.emoji, style: TextStyle(fontSize: 56.sp)),
                          SizedBox(height: 12.h),
                          Text(
                            q.clue,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17.sp,
                              fontWeight: FontWeight.bold,
                              height: 1.6,
                              color: AppColorManager.deepTealText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    ...q.options.map((opt) {
                      final isRight = _solved && opt == q.correctName;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: ElevatedButton(
                          onPressed: _solved ? null : () => _pick(opt),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isRight
                                ? AppColorManager.success
                                : Colors.white,
                            foregroundColor: isRight
                                ? Colors.white
                                : AppColorManager.deepTealText,
                            elevation: 0,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            side: BorderSide(
                              color: isRight
                                  ? AppColorManager.success
                                  : color.withOpacity(0.4),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          child: Text(
                            opt,
                            style: GoogleFonts.amiri(
                              fontSize: 26.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                    if (_hint != null) ...[
                      SizedBox(height: 10.h),
                      Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: _solved
                              ? const Color(0xFFEAF7F1)
                              : const Color(0xFFFFF8E1),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Text(
                          _hint!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColorManager.deepTealText,
                          ),
                        ),
                      ),
                    ],
                    if (_solved) ...[
                      SizedBox(height: 16.h),
                      SizedBox(
                        height: 50.h,
                        child: ElevatedButton(
                          onPressed: _next,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: color,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            _index ==
                                    KidsContentData.allahNamesQuestions.length -
                                        1
                                ? 'إنهاء اللعبة والحصول على نجمتين ⭐'
                                : 'السؤال التالي',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _GameWinView extends StatelessWidget {
  const _GameWinView({
    required this.title,
    required this.color,
    required this.onBack,
  });

  final String title;
  final Color color;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: ZoomIn(
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(color: Colors.amber.shade400, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KidsCelebrationLottie(
                  style: KidsCelebrationStyle.trophy,
                  size: 150.w,
                ),
                SizedBox(height: 8.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColorManager.deepTealText,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'حصلت على نجمتين جديدتين في ألبومك!',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.amber.shade900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 18.h),
                ElevatedButton(
                  onPressed: onBack,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: const Text('العودة للألعاب'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
