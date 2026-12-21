import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

class ShehadaScreen extends StatelessWidget {
  const ShehadaScreen({super.key});

  static const String _arabicShehada =
      'أشهد أن لا إله إلا الله وأشهد أن محمداً رسول الله';
  static const String _englishShehada =
      'I bear witness that there is no god but Allah, and I bear witness that Muhammad is the Messenger of Allah.';

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الشهادة'),
          actions: [
            IconButton(
              icon: const Icon(Icons.share_rounded),
              onPressed: () async {
                await SharePlus.instance.share(
                  ShareParams(text: '$_arabicShehada\n\n$_englishShehada'),
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ShehadaCard(
                label: 'العربية',
                text: _arabicShehada,
                isArabic: true,
                primary: primary,
                onCopy: () => _copyText(context, _arabicShehada),
              ),
              SizedBox(height: 18.h),
              _ShehadaCard(
                label: 'English',
                text: _englishShehada,
                isArabic: false,
                primary: primary,
                onCopy: () => _copyText(context, _englishShehada),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyText(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم النسخ بنجاح'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}

class _ShehadaCard extends StatelessWidget {
  const _ShehadaCard({
    required this.label,
    required this.text,
    required this.isArabic,
    required this.primary,
    required this.onCopy,
  });

  final String label;
  final String text;
  final bool isArabic;
  final Color primary;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(22.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: primary.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'نسخ',
                icon: Icon(Icons.copy_rounded, size: 20.sp, color: primary),
                onPressed: onCopy,
              ),
            ],
          ),
          SizedBox(height: 18.h),
          Directionality(
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: isArabic
                  ? GoogleFonts.amiri(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.9,
                      color: primary,
                    )
                  : TextStyle(
                      fontSize: 18.sp,
                      height: 1.7,
                      fontWeight: FontWeight.w600,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
