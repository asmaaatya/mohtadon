import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/ayah_notes_service.dart';
import 'package:mohtadon/core/services/khatma_service.dart';
import 'package:mohtadon/core/services/quran_database_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/quran/data/models/khatma_plan_model.dart';
import 'package:mohtadon/features/quran/data/models/quran_models.dart';
import 'package:mohtadon/features/quran/presentation/controllers/quran_cubit.dart';
import 'package:mohtadon/features/quran/presentation/screens/khatma_screen.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_search_screen.dart';
import 'package:mohtadon/features/quran/presentation/widgets/ayah_inspector_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranMushafScreen extends StatefulWidget {
  const QuranMushafScreen({
    super.key,
    this.initialPage = 1,
    this.isWirdMode = false,
    this.wirdType,
  });

  final int initialPage;
  final bool isWirdMode;
  final KhatmaType? wirdType;

  @override
  State<QuranMushafScreen> createState() => _QuranMushafScreenState();
}

class _QuranMushafScreenState extends State<QuranMushafScreen> {
  static const String _khatmDuaa =
      'اللَّهُمَّ ارْحَمْنِي بِالقُرْآنِ وَاجْعَلْهُ لِي إِمَاماً وَنُوراً وَهُدًى وَرَحْمَةً، اللَّهُمَّ ذَكِّرْنِي مِنْهُ مَا نُسِّيتُ وَعَلِّمْنِي مِنْهُ مَا جَهِلْتُ وَارْزُقْنِي تِلاَوَتَهُ آنَاءَ اللَّيْلِ وَأَطْرَافَ النَّهَارِ وَاجْعَلْهُ لِي حُجَّةً يَا رَبَّ العَالَمِينَ.';

  late final PageController _pageController;
  late int _currentPage;
  double _fontSize = 24;
  bool _isSaved = false;
  QuranPageMeta? _currentMeta;
  final Map<int, List<QuranAyaModel>> _pageCache = {};
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, AppConstants.totalQuranPages);
    _pageController = PageController(initialPage: _currentPage - 1);
    unawaited(_loadPreferences());
    unawaited(_onPageUpdated(_currentPage, fromSwipe: false));
  }

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    _pageController.dispose();
    super.dispose();
  }

  void _openAyahInspector(QuranAyaModel aya) {
    unawaited(HapticFeedback.selectionClick());
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AyahInspectorSheet(aya: aya),
    );
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSize = prefs.getDouble(AppConstants.prefQuranFontSize);
    if (savedSize != null && mounted) {
      setState(() => _fontSize = savedSize.clamp(18, 36));
    }
  }

  Future<void> _onPageUpdated(int pageNumber, {required bool fromSwipe}) async {
    final previousPage = _currentPage;
    unawaited(QuranCubit.saveLastReadPage(pageNumber));

    // When advancing forward through the Mushaf with an active pages-based plan,
    // automatically count the page the user just finished reading.
    if (fromSwipe && pageNumber == previousPage + 1) {
      final khatma = di<KhatmaService>();
      final activePlan = widget.wirdType != null
          ? khatma.planFor(widget.wirdType!)
          : khatma.plan.value;
      if (activePlan.isActive && activePlan.unit == KhatmaUnit.pages) {
        final result = await khatma.markPageRead(
          previousPage,
          type: activePlan.type,
        );
        _handleWirdResult(result, khatma.planFor(activePlan.type));
      }
    }

    final db = di<QuranDatabaseService>();
    final meta = await db.getPageMeta(pageNumber);
    final saved = await QuranCubit.isPageSaved(pageNumber);
    if (!mounted) return;
    setState(() {
      _currentPage = pageNumber;
      _currentMeta = meta;
      _isSaved = saved;
    });
  }

  Future<void> _markCurrentWirdStep(KhatmaPlanModel activePlan) async {
    final khatma = di<KhatmaService>();
    if (!activePlan.isActive) return;
    unawaited(HapticFeedback.lightImpact());
    final WirdMarkResult result;
    if (activePlan.unit == KhatmaUnit.pages) {
      result = await khatma.markPageRead(_currentPage, type: activePlan.type);
    } else {
      result = await khatma.advanceByUnits(type: activePlan.type, count: 1);
    }
    _handleWirdResult(result, khatma.planFor(activePlan.type));
  }

  void _handleWirdResult(WirdMarkResult result, KhatmaPlanModel updatedPlan) {
    if (!mounted) return;
    if (result.justCompletedKhatma) {
      unawaited(HapticFeedback.heavyImpact());
      showDialog<void>(
        context: context,
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('ما شاء الله! أتممت ختم القرآن الكريم'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'تقبّل الله منك وجعله شفيعاً لك. اقرأ دعاء ختم القرآن:',
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    _khatmDuaa,
                    textAlign: TextAlign.justify,
                    style: GoogleFonts.amiri(fontSize: 20.sp, height: 1.8),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('آمين'),
              ),
            ],
          ),
        ),
      );
    } else if (result.justCompletedTodayWird) {
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColorManager.success,
          content: Text(
            'ما شاء الله! أتممت وردك اليومي (${updatedPlan.dailyPagesTarget} صفحة) • السلسلة: ${updatedPlan.streakDays} يوم',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<List<QuranAyaModel>> _getPageAyat(int pageNumber) async {
    if (_pageCache.containsKey(pageNumber)) {
      return _pageCache[pageNumber]!;
    }
    final ayat = await di<QuranDatabaseService>().getPageAyat(pageNumber);
    _pageCache[pageNumber] = ayat;
    return ayat;
  }

  Future<void> _toggleBookmark() async {
    final meta = _currentMeta;
    final nowSaved = await QuranCubit.toggleSavedPage(
      SavedQuranPageModel(
        pageNumber: _currentPage,
        soraName: meta?.soraName ?? '',
        jozz: meta?.jozz ?? 1,
      ),
    );
    if (!mounted) return;
    setState(() => _isSaved = nowSaved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nowSaved
              ? 'تم حفظ الصفحة $_currentPage في المحفوظات'
              : 'تم إزالة الصفحة $_currentPage من المحفوظات',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showFontSizeSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'حجم خط المصحف (${_fontSize.round()})',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Slider(
                      value: _fontSize,
                      min: 18,
                      max: 36,
                      divisions: 18,
                      onChanged: (value) async {
                        setModalState(() => _fontSize = value);
                        setState(() => _fontSize = value);
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setDouble(
                          AppConstants.prefQuranFontSize,
                          value,
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showJumpToPageDialog() async {
    final controller = TextEditingController(text: '$_currentPage');
    final target = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('الانتقال إلى صفحة'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'أدخل رقم الصفحة (1 - 604)',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () {
                  final parsed = int.tryParse(controller.text.trim());
                  if (parsed != null &&
                      parsed >= 1 &&
                      parsed <= AppConstants.totalQuranPages) {
                    Navigator.pop(ctx, parsed);
                  }
                },
                child: const Text('انتقال'),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();
    if (target != null && mounted) {
      _pageController.jumpToPage(target - 1);
    }
  }

  String _toArabicDigits(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((c) => arabicDigits[int.parse(c)])
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final pageBg = isDark
        ? AppColorManager.mushafDarkPaper
        : AppColorManager.mushafLightPaper;
    final khatmaService = di<KhatmaService>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: pageBg,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _currentMeta != null && _currentMeta!.soraName.isNotEmpty
                    ? 'سورة ${_currentMeta!.soraName}'
                    : 'المصحف الشريف',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              Text(
                'الجزء ${_currentMeta?.jozz ?? 1} • صفحة $_currentPage من ${AppConstants.totalQuranPages}',
                style: TextStyle(fontSize: 11.sp),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'حفظ الصفحة',
              icon: Icon(
                _isSaved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: _isSaved ? Colors.amber : null,
              ),
              onPressed: _toggleBookmark,
            ),
            IconButton(
              tooltip: 'حجم الخط',
              icon: const Icon(Icons.format_size_rounded),
              onPressed: _showFontSizeSheet,
            ),
            IconButton(
              tooltip: 'الانتقال لصفحة',
              icon: const Icon(Icons.menu_book_outlined),
              onPressed: _showJumpToPageDialog,
            ),
            IconButton(
              tooltip: 'بحث في القرآن',
              icon: const Icon(Icons.search_rounded),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const QuranSearchScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Live Daily Wird Banner when a Khatma plan is active
            ValueListenableBuilder<Map<KhatmaType, KhatmaPlanModel>>(
              valueListenable: khatmaService.plans,
              builder: (context, plansMap, _) {
                final plan = widget.wirdType != null
                    ? (plansMap[widget.wirdType!] ??
                          KhatmaPlanModel(type: widget.wirdType!))
                    : khatmaService.plan.value;
                if (!plan.isActive) return const SizedBox.shrink();
                final accent = plan.isTodayWirdCompleted
                    ? AppColorManager.success
                    : primary;
                final unitSingular = KhatmaPlanModel.unitSingular(plan.unit);
                final typeShort = KhatmaPlanModel.typeShortLabel(plan.type);
                final pageAlreadyReadToday =
                    plan.unit == KhatmaUnit.pages &&
                    plan.todayPagesRead.contains(_currentPage);

                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => KhatmaScreen(initialType: plan.type),
                      ),
                    );
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(isDark ? 0.2 : 0.1),
                      border: Border(
                        bottom: BorderSide(color: accent.withOpacity(0.25)),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              plan.isTodayWirdCompleted
                                  ? Icons.verified_rounded
                                  : Icons.auto_stories_rounded,
                              color: accent,
                              size: 16.sp,
                            ),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Text(
                                plan.isTodayWirdCompleted
                                    ? 'أتممت ورد $typeShort ✓ (${plan.todayReadCount}/${plan.dailyTarget})'
                                    : 'ورد $typeShort: ${plan.todayReadCount} / ${plan.dailyTarget} $unitSingular • متبقي ${plan.todayRemainingPages}',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.bold,
                                  color: accent,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: pageAlreadyReadToday
                                  ? null
                                  : () => _markCurrentWirdStep(plan),
                              borderRadius: BorderRadius.circular(14.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: pageAlreadyReadToday
                                      ? AppColorManager.success
                                      : accent,
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Text(
                                  plan.unit == KhatmaUnit.pages
                                      ? (pageAlreadyReadToday
                                            ? 'قُرئت ✓'
                                            : 'تمت الصفحة ✓')
                                      : '+1 $unitSingular ✓',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6.r),
                          child: LinearProgressIndicator(
                            value: plan.todayProgress,
                            minHeight: 4.h,
                            backgroundColor: accent.withOpacity(0.18),
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: AppConstants.totalQuranPages,
                onPageChanged: (index) =>
                    _onPageUpdated(index + 1, fromSwipe: true),
                itemBuilder: (context, index) {
                  final pageNum = index + 1;
                  return FutureBuilder<List<QuranAyaModel>>(
                    future: _getPageAyat(pageNum),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting &&
                          !_pageCache.containsKey(pageNum)) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final ayat = snapshot.data ?? const [];
                      if (ayat.isEmpty) {
                        return const Center(child: Text('تعذر تحميل الصفحة'));
                      }

                      return ValueListenableBuilder<List<AyahNoteModel>>(
                        valueListenable: di<AyahNotesService>().notes,
                        builder: (context, notesList, _) {
                          final noteKeys = notesList.map((n) => n.key).toSet();
                          return _buildMushafPage(
                            context: context,
                            pageNum: pageNum,
                            ayat: ayat,
                            primary: primary,
                            isDark: isDark,
                            noteKeys: noteKeys,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMushafPage({
    required BuildContext context,
    required int pageNum,
    required List<QuranAyaModel> ayat,
    required Color primary,
    required bool isDark,
    required Set<String> noteKeys,
  }) {
    final sections = <Widget>[];
    var currentSpans = <InlineSpan>[];

    void flushSpans() {
      if (currentSpans.isEmpty) return;
      sections.add(
        RichText(
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          text: TextSpan(
            style: GoogleFonts.amiri(
              fontSize: _fontSize.sp,
              height: 2.05,
              color: isDark ? const Color(0xFFECE7DC) : const Color(0xFF1F1B16),
            ),
            children: List<InlineSpan>.from(currentSpans),
          ),
        ),
      );
      currentSpans = [];
    }

    for (final aya in ayat) {
      if (aya.ayaNo == 1) {
        flushSpans();
        sections.add(
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(vertical: 12.h),
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
            decoration: BoxDecoration(
              color: primary.withOpacity(isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: primary.withOpacity(0.45), width: 1.2),
            ),
            child: Text(
              'سورة ${aya.soraNameAr}',
              textAlign: TextAlign.center,
              style: GoogleFonts.amiri(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: primary,
              ),
            ),
          ),
        );

        if (aya.sora != 1 && aya.sora != 9) {
          sections.add(
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                textAlign: TextAlign.center,
                style: GoogleFonts.amiri(
                  fontSize: (_fontSize * 0.92).sp,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
            ),
          );
        }
      }

      // Clean trailing Arabic-Indic digits if already embedded at end of aya_text
      final cleanText = aya.ayaText
          .replaceAll(RegExp(r'[\u0660-\u0669\u06F0-\u06F9]+$'), '')
          .trim();
      final hasNote = noteKeys.contains('${aya.sora}:${aya.ayaNo}');
      final recognizer = TapGestureRecognizer()
        ..onTap = () => _openAyahInspector(aya);
      _recognizers.add(recognizer);

      currentSpans.add(
        TextSpan(
          text: '$cleanText ',
          recognizer: recognizer,
          style: hasNote
              ? TextStyle(
                  backgroundColor: primary.withOpacity(isDark ? 0.24 : 0.13),
                )
              : null,
        ),
      );
      currentSpans.add(
        TextSpan(
          text: hasNote
              ? '﴿${_toArabicDigits(aya.ayaNo)}✦﴾ '
              : '﴿${_toArabicDigits(aya.ayaNo)}﴾ ',
          recognizer: recognizer,
          style: GoogleFonts.amiri(
            fontSize: (_fontSize * 0.82).sp,
            color: hasNote ? AppColorManager.accentOrange : primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    flushSpans();

    return Container(
      margin: EdgeInsets.all(12.w),
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: primary.withOpacity(0.28), width: 1.5),
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: sections,
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'اضغط على أي آية للتفسير أو التدوين',
                style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
              ),
              Text(
                '— ${_toArabicDigits(pageNum)} —',
                style: GoogleFonts.amiri(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
