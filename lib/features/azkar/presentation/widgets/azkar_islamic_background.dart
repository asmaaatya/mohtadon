import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

/// Subtle geometric Islamic lattice background harmonized with Mohtadon's
/// Light (`#F6F8F7` / `#EBF3F3`) and Dark (`#0E181B` / `#152428`) theme tokens.
class AzkarIslamicBackground extends StatelessWidget {
  const AzkarIslamicBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseTop = isDark
        ? AppColorManager.darkBackground
        : AppColorManager.lightBackground;
    final baseMid = isDark
        ? AppColorManager.darkSurface
        : AppColorManager.primarySoft.withOpacity(0.55);
    final baseBottom = isDark
        ? AppColorManager.darkBackground
        : AppColorManager.lightBackground;
    final patternColor = isDark
        ? AppColorManager.primaryLight.withOpacity(0.045)
        : AppColorManager.primary.withOpacity(0.045);

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [baseTop, baseMid, baseBottom],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _IslamicPatternPainter(color: patternColor),
          ),
        ),
        child,
      ],
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  const _IslamicPatternPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    const tile = 76.0;
    final cols = (size.width / tile).ceil() + 1;
    final rows = (size.height / tile).ceil() + 1;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = c * tile + (r.isOdd ? tile / 2 : 0);
        final cy = r * tile;
        _drawEightPointStar(canvas, Offset(cx, cy), 18, paint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final r = i.isEven ? radius : radius * 0.56;
      final angle = -math.pi / 2 + i * (math.pi / 8);
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _IslamicPatternPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
