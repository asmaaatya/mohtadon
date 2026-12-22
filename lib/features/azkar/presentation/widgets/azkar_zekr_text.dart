import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

/// Renders Arabic Zekr / Quranic text with decorative 16-point verse seals
/// styled with Mohtadon's brand teal palette.
class AzkarZekrText extends StatelessWidget {
  const AzkarZekrText({
    required this.text,
    required this.fontSize,
    super.key,
    this.isQuran = false,
  });

  final String text;
  final double fontSize;
  final bool isQuran;

  static const _bismillah = 'بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColorManager.darkText
        : AppColorManager.deepTealText;
    final accentColor = isDark
        ? AppColorManager.primaryLight
        : AppColorManager.primary;

    var workingText = text.trim();
    String? headerText;
    String? referenceText;

    if (workingText.startsWith(_bismillah)) {
      headerText = _bismillah;
      workingText = workingText.substring(_bismillah.length).trim();
    }

    final refMatch = RegExp(r'\[([^\]]+)\]\s*$').firstMatch(workingText);
    if (refMatch != null) {
      referenceText = refMatch.group(1)?.trim();
      workingText = workingText.substring(0, refMatch.start).trim();
    }

    final verses = _numberedVerses(workingText);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (headerText != null) ...[
          Text(
            headerText,
            textAlign: TextAlign.center,
            style: GoogleFonts.amiri(
              color: accentColor,
              fontSize: fontSize * 0.88,
              fontWeight: FontWeight.bold,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
        ],
        RichText(
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          text: TextSpan(
            style: GoogleFonts.amiri(
              color: textColor,
              fontSize: fontSize,
              height: 1.85,
              fontWeight: FontWeight.w700,
            ),
            children: verses == null
                ? [TextSpan(text: workingText)]
                : [
                    if (isQuran)
                      TextSpan(
                        text: '﴿ ',
                        style: TextStyle(color: accentColor),
                      ),
                    for (var i = 0; i < verses.length; i++) ...[
                      TextSpan(text: verses[i].text),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: _VerseNumberSeal(number: verses[i].number),
                      ),
                      if (i < verses.length - 1) const TextSpan(text: ' '),
                    ],
                    if (isQuran)
                      TextSpan(
                        text: ' ﴾',
                        style: TextStyle(color: accentColor),
                      ),
                  ],
          ),
        ),
        if (referenceText != null && referenceText.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            referenceText,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accentColor,
              fontSize: (fontSize * 0.56).clamp(11.0, 16.0),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  static List<_VersePart>? _numberedVerses(String text) {
    final (count, startVerseNumber) = switch (text) {
      String s when s.startsWith('قُلْ هُوَ ٱللَّهُ أَحَدٌ') => (4, 1),
      String s when s.startsWith('قُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ') => (5, 1),
      String s when s.startsWith('قُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ') => (6, 1),
      String s when s.startsWith('آمَنَ الرَّسُولُ') => (2, 285),
      String s
          when s.startsWith('الله لا إلـه') ||
              s.startsWith('اللَّهُ لَا إِلَٰهَ') =>
        (1, 255),
      _ => (0, 0),
    };
    if (count == 0) return null;

    if (startVerseNumber == 255) {
      return [_VersePart(text.trim(), 255)];
    }

    final parts = text.split('،');
    if (parts.length < count) return null;

    return parts.take(count).indexed.map((entry) {
      final number = entry.$1 + startVerseNumber;
      final verse = entry.$2.trim().replaceFirst(RegExp(r'[.]$'), '');
      return _VersePart(verse, number);
    }).toList();
  }
}

class _VersePart {
  const _VersePart(this.text, this.number);

  final String text;
  final int number;
}

class _VerseNumberSeal extends StatelessWidget {
  const _VerseNumberSeal({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sealAccent = isDark
        ? AppColorManager.primaryLight
        : AppColorManager.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: CustomPaint(
        painter: _VerseSealPainter(
          surfaceColor: isDark
              ? AppColorManager.darkCard
              : AppColorManager.primarySoft,
          accentColor: sealAccent,
        ),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Center(
            child: Text(
              _arabicDigits(number),
              style: TextStyle(
                color: sealAccent,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _arabicDigits(int value) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return value.toString().split('').map((d) => digits[int.parse(d)]).join();
  }
}

class _VerseSealPainter extends CustomPainter {
  const _VerseSealPainter({
    required this.surfaceColor,
    required this.accentColor,
  });

  final Color surfaceColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final points = <Offset>[];
    for (var i = 0; i < 16; i++) {
      final radius = i.isEven ? size.width * 0.48 : size.width * 0.36;
      final angle = -math.pi / 2 + i * (math.pi / 8);
      points.add(
        center + Offset(radius * math.cos(angle), radius * math.sin(angle)),
      );
    }

    final seal = Path()..addPolygon(points, true);
    canvas.drawPath(
      seal,
      Paint()
        ..color = surfaceColor
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      seal,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(
      center,
      size.width * 0.28,
      Paint()
        ..color = accentColor.withOpacity(0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _VerseSealPainter oldDelegate) => false;
}
