import 'dart:async';

import 'package:dotlottie_flutter/dotlottie_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';

enum KidsCelebrationStyle {
  /// Golden trophy with bursting stars (for game wins & completed stories).
  trophy,

  /// Sparkling star swirl & golden star pop (for zekr & daily small steps).
  starBurst,
}

/// Reusable dotLottie celebration widget powered by the official
/// `dotlottie_flutter` player for Kids Corner rewards.
class KidsCelebrationLottie extends StatefulWidget {
  const KidsCelebrationLottie({
    super.key,
    this.style = KidsCelebrationStyle.trophy,
    this.size = 140,
    this.repeat = true,
  });

  final KidsCelebrationStyle style;
  final double size;
  final bool repeat;

  /// Relative path under `assets/` as required by `DotLottieView` when
  /// `sourceType == 'asset'` (the plugin automatically prepends `'assets/'`).
  String get assetPath => switch (style) {
    KidsCelebrationStyle.trophy => 'lottie/kids_celebration.json',
    KidsCelebrationStyle.starBurst => 'lottie/kids_star_burst.json',
  };

  /// Full Flutter asset bundle key.
  String get fullAssetPath => 'assets/$assetPath';

  @override
  State<KidsCelebrationLottie> createState() => _KidsCelebrationLottieState();
}

class _KidsCelebrationLottieState extends State<KidsCelebrationLottie> {
  bool _hasError = false;

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: Center(
          child: Text(
            widget.style == KidsCelebrationStyle.trophy ? '🏆⭐' : '⭐✨',
            style: TextStyle(fontSize: widget.size * 0.35),
          ),
        ),
      );
    }

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: DotLottieView(
        sourceType: 'asset',
        source: widget.assetPath,
        autoplay: true,
        loop: widget.repeat,
        fit: BoxFit.contain,
        useFrameInterpolation: true,
        onLoadError: () {
          if (mounted) {
            setState(() => _hasError = true);
          }
        },
      ),
    );
  }
}

/// Gentle, joyful dotLottie celebration popup that auto-dismisses after a
/// moment or when tapped — ideal for Kids Corner daily small steps.
class KidsCelebrationDialog {
  KidsCelebrationDialog._();

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    KidsCelebrationStyle style = KidsCelebrationStyle.starBurst,
    Duration autoDismissAfter = const Duration(milliseconds: 2400),
  }) async {
    var closed = false;
    final dialogFuture = showDialog<void>(
      context: context,
      barrierColor: Colors.black38,
      builder: (dialogCtx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: GestureDetector(
              onTap: () {
                if (!closed) {
                  closed = true;
                  Navigator.of(dialogCtx).pop();
                }
              },
              child: Container(
                padding: EdgeInsets.all(22.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: Colors.amber.shade400, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.25),
                      blurRadius: 20.r,
                      offset: Offset(0, 8.h),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    KidsCelebrationLottie(
                      style: style,
                      size: 130.w,
                      repeat: false,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColorManager.deepTealText,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: Colors.amber.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    unawaited(
      Future<void>.delayed(autoDismissAfter, () {
        if (!closed && context.mounted) {
          closed = true;
          Navigator.of(context, rootNavigator: true).maybePop();
        }
      }),
    );

    await dialogFuture;
    closed = true;
  }
}
