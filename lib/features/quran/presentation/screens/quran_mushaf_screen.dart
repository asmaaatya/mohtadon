import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/quran_database_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/features/quran/data/models/quran_models.dart';
import 'package:mohtadon/features/quran/presentation/controllers/quran_cubit.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranMushafScreen extends StatefulWidget {
  const QuranMushafScreen({super.key, this.initialPage = 1});

  final int initialPage;

  @override
  State<QuranMushafScreen> createState() => _QuranMushafScreenState();
}

class _QuranMushafScreenState extends State<QuranMushafScreen> {
  late final PageController _pageController;
  late int _currentPage;
  double _fontSize = 24;
  bool _isSaved = false;
  QuranPageMeta? _currentMeta;
  final Map<int, List<QuranAyaModel>> _pageCache = {};

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage.clamp(1, AppConstants.totalQuranPages);
    _pageController = PageController(initialPage: _currentPage - 1);
    unawaited(_loadPreferences());
    unawaited(_onPageUpdated(_currentPage));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSize = prefs.getDouble(AppConstants.prefQuranFontSize);
    if (savedSize != null && mounted) {
      setState(() => _fontSize = savedSize.clamp(18, 36));
    }
  }

  Future<void> _onPageUpdated(int pageNumber) async {
    unawaited(QuranCubit.saveLastReadPage(pageNumber));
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
    final pageBg = isDark ? const Color(0xFF14181A) : const Color(0xFFFDF8EE);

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
        body: PageView.builder(
          controller: _pageController,
          itemCount: AppConstants.totalQuranPages,
          onPageChanged: (index) => _onPageUpdated(index + 1),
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

                return _buildMushafPage(
                  context: context,
                  pageNum: pageNum,
                  ayat: ayat,
                  primary: primary,
                  isDark: isDark,
                );
              },
            );
          },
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

      currentSpans.add(TextSpan(text: '$cleanText '));
      currentSpans.add(
        TextSpan(
          text: '﴿${_toArabicDigits(aya.ayaNo)}﴾ ',
          style: GoogleFonts.amiri(
            fontSize: (_fontSize * 0.82).sp,
            color: primary,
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
          SizedBox(height: 8.h),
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
    );
  }
}
