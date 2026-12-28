import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/quran_database_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/kids_corner/data/kids_content_data.dart';
import 'package:mohtadon/features/kids_corner/data/models/kids_models.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_celebration_widget.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_mushaf_screen.dart';

class KidsQuranScreen extends StatelessWidget {
  const KidsQuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = di<KidsCornerService>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: AppColorManager.primary,
          title: const Text('قرآني الصغير 📖'),
        ),
        body: ValueListenableBuilder<KidsCornerState>(
          valueListenable: service.state,
          builder: (context, state, _) {
            final masteredCount = state.completedKidsSurahs.length;
            final totalSurahs = KidsContentData.kidsShortSurahs.length;

            return SingleChildScrollView(
              padding: EdgeInsets.all(18.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Banner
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
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColorManager.primary.withOpacity(0.24),
                          blurRadius: 16.r,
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
                                    'ورد القرآن اليوم يا ${state.childName} 🌟',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    state.todayQuranAyatCount > 0
                                        ? 'قرأت اليوم ${state.todayQuranAyatCount} آية — ما شاء الله!'
                                        : 'اقرأ سورة قصيرة أو كم آية وخد نجوم حلوة!',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.92),
                                      fontSize: 12.sp,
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
                                color: Colors.white.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              child: Text(
                                '$masteredCount / $totalSurahs سور',
                                style: TextStyle(
                                  color: Colors.white,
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
                            value: totalSurahs == 0
                                ? 0
                                : (masteredCount / totalSurahs).clamp(0.0, 1.0),
                            minHeight: 7.h,
                            backgroundColor: Colors.white.withOpacity(0.25),
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),

                  // Quick Reading Log (Reading with Mom / Dad from Mushaf)
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColorManager.primary.withOpacity(0.24),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'قرأت من المصحف مع ماما أو بابا اليوم؟ 💛',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColorManager.deepTealText,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickReadChip(
                                emoji: '🌱',
                                label: '3 آيات',
                                onTap: () => _logQuick(
                                  context,
                                  service,
                                  state.childName,
                                  ayatCount: 3,
                                  label: '3 آيات',
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _QuickReadChip(
                                emoji: '🌟',
                                label: '5 آيات',
                                onTap: () => _logQuick(
                                  context,
                                  service,
                                  state.childName,
                                  ayatCount: 5,
                                  label: '5 آيات',
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: _QuickReadChip(
                                emoji: '🏆',
                                label: 'صفحة كاملة',
                                onTap: () => _logQuick(
                                  context,
                                  service,
                                  state.childName,
                                  ayatCount: 15,
                                  label: 'صفحة كاملة',
                                  trophy: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColorManager.primary,
                            side: BorderSide(
                              color: AppColorManager.primary.withOpacity(0.45),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const QuranMushafScreen(initialPage: 582),
                            ),
                          ),
                          icon: const Icon(Icons.menu_book_rounded),
                          label: const Text('افتح المصحف على جزء عمّ 📖'),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // 10 Short Surahs for Kids
                  Row(
                    children: [
                      Icon(
                        Icons.auto_stories_rounded,
                        color: AppColorManager.primary,
                        size: 20.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'السور القصيرة للأبطال',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColorManager.deepTealText,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  ...KidsContentData.kidsShortSurahs.map((surah) {
                    final completed = state.completedKidsSurahs.contains(
                      surah.id,
                    );
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                _KidsSurahReaderScreen(surah: surah),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(18.r),
                        child: Container(
                          padding: EdgeInsets.all(14.w),
                          decoration: BoxDecoration(
                            color: completed
                                ? AppColorManager.success.withOpacity(0.08)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(
                              color: completed
                                  ? AppColorManager.success
                                  : surah.accentColor.withOpacity(0.28),
                              width: completed ? 1.8 : 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52.w,
                                height: 52.w,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: surah.accentColor.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(15.r),
                                ),
                                child: Text(
                                  surah.emoji,
                                  style: TextStyle(fontSize: 26.sp),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          surah.title,
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.bold,
                                            color: AppColorManager.deepTealText,
                                          ),
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          '(${surah.ayatCount} آيات)',
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            color: surah.accentColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 3.h),
                                    Text(
                                      surah.simpleMeaning,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                completed
                                    ? Icons.star_rounded
                                    : Icons.chevron_left_rounded,
                                color: completed
                                    ? Colors.amber.shade600
                                    : surah.accentColor,
                                size: 26.sp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _logQuick(
    BuildContext context,
    KidsCornerService service,
    String childName, {
    required int ayatCount,
    required String label,
    bool trophy = false,
  }) async {
    unawaited(HapticFeedback.lightImpact());
    await service.logQuickQuranReading(ayatCount: ayatCount, label: label);
    if (!context.mounted) return;
    unawaited(
      KidsCelebrationDialog.show(
        context,
        style: trophy
            ? KidsCelebrationStyle.trophy
            : KidsCelebrationStyle.starBurst,
        title: 'ما شاء الله يا $childName! 📖',
        subtitle: trophy
            ? 'قرأت $label وحصلت على نجمتين ⭐⭐'
            : 'قرأت $label وحصلت على نجمة جديدة ⭐',
      ),
    );
  }
}

class _QuickReadChip extends StatelessWidget {
  const _QuickReadChip({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: AppColorManager.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColorManager.primary.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(emoji, style: TextStyle(fontSize: 22.sp)),
            SizedBox(height: 4.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: AppColorManager.deepTealText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KidsSurahReaderScreen extends StatefulWidget {
  const _KidsSurahReaderScreen({required this.surah});

  final KidsSurahItem surah;

  @override
  State<_KidsSurahReaderScreen> createState() => _KidsSurahReaderScreenState();
}

class _KidsSurahReaderScreenState extends State<_KidsSurahReaderScreen> {
  final FlutterTts _tts = FlutterTts();
  List<QuranAyaModel> _ayat = const [];
  bool _loading = true;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSurah());
    unawaited(_initTts());
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.38);
      await _tts.setPitch(1.06);
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
      });
    } catch (_) {}
  }

  Future<void> _loadSurah() async {
    try {
      final list = await di<QuranDatabaseService>().getSurahAyat(
        widget.surah.surahNumber,
      );
      if (mounted) {
        setState(() {
          _ayat = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    super.dispose();
  }

  Future<void> _toggleListen() async {
    if (_isSpeaking) {
      await _tts.stop();
      if (mounted) setState(() => _isSpeaking = false);
      return;
    }
    if (_ayat.isEmpty) return;
    final speechText = _ayat.map((a) => a.ayaTextEmlaey).join(' . ');
    setState(() => _isSpeaking = true);
    try {
      await _tts.speak(speechText);
    } catch (_) {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  Future<void> _markSurahRead() async {
    unawaited(HapticFeedback.mediumImpact());
    final service = di<KidsCornerService>();
    final childName = service.state.value.childName;
    await service.completeKidsSurah(
      surahId: widget.surah.id,
      surahTitle: widget.surah.title,
      ayatCount: widget.surah.ayatCount,
    );
    if (!mounted) return;
    await KidsCelebrationDialog.show(
      context,
      style: KidsCelebrationStyle.trophy,
      title: 'أحسنت يا $childName! 🏆',
      subtitle: 'أنهيت قراءة ${widget.surah.title} وحصلت على نجوم جديدة ⭐⭐',
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.surah.accentColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: accent,
          title: Text(widget.surah.title),
          actions: [
            IconButton(
              tooltip: 'فتح في المصحف',
              icon: const Icon(Icons.menu_book_rounded),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      QuranMushafScreen(initialPage: widget.surah.mushafPage),
                ),
              ),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: EdgeInsets.all(18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Simple Child-Friendly Meaning Card
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: accent.withOpacity(0.28)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            widget.surah.emoji,
                            style: TextStyle(fontSize: 32.sp),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              widget.surah.simpleMeaning,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColorManager.deepTealText,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 14.h),

                    // Listen Button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: accent,
                        backgroundColor: Colors.white,
                        side: BorderSide(color: accent, width: 1.4),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                      ),
                      onPressed: _toggleListen,
                      icon: Icon(
                        _isSpeaking
                            ? Icons.stop_circle_outlined
                            : Icons.volume_up_rounded,
                      ),
                      label: Text(
                        _isSpeaking ? 'إيقاف القراءة' : 'اسمع السورة 🔊',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Surah Ayat Card (Loaded directly from official quran.db)
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: AppColorManager.mushafLightPaper,
                        borderRadius: BorderRadius.circular(22.r),
                        border: Border.all(
                          color: accent.withOpacity(0.32),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          if (widget.surah.surahNumber != 1) ...[
                            Text(
                              'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.amiri(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.bold,
                                color: accent,
                              ),
                            ),
                            SizedBox(height: 12.h),
                          ],
                          ..._ayat.map((aya) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 12.h),
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 10.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.75),
                                  borderRadius: BorderRadius.circular(14.r),
                                ),
                                child: Text(
                                  aya.ayaText,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.amiri(
                                    fontSize: 25.sp,
                                    height: 1.9,
                                    fontWeight: FontWeight.bold,
                                    color: AppColorManager.deepTealText,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Complete Surah Button -> Celebrates with dotLottie!
                    SizedBox(
                      height: 54.h,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        onPressed: _markSurahRead,
                        icon: const Icon(Icons.star_rounded),
                        label: Text(
                          'قرأتها بحمد الله! خُذ نجوماً ⭐',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
      ),
    );
  }
}
