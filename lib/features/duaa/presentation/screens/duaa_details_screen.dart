import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/features/duaa/data/models/duaa_model.dart';
import 'package:share_plus/share_plus.dart';

class DuaaDetailsScreen extends StatelessWidget {
  const DuaaDetailsScreen({super.key, required this.duaa});

  final DuaaModel duaa;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(duaa.category),
          actions: [
            IconButton(
              tooltip: 'نسخ الدعاء',
              icon: const Icon(Icons.copy_rounded),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: duaa.zekr));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم نسخ الدعاء'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'مشاركة الدعاء',
              icon: const Icon(Icons.share_rounded),
              onPressed: () async {
                await SharePlus.instance.share(
                  ShareParams(text: '${duaa.category}\n\n${duaa.zekr}'),
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: primary.withOpacity(0.18)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 16.r,
                  offset: Offset(0, 6.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    duaa.category,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: primary,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  duaa.zekr,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiri(fontSize: 24.sp, height: 2.0),
                ),
                SizedBox(height: 22.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_book_outlined,
                        size: 14.sp,
                        color: primary,
                      ),
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          duaa.reference.isNotEmpty
                              ? 'المصدر: ${duaa.reference}'
                              : 'المصدر: حصن المسلم — من أدعية الكتاب والسنة',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
