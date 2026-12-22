import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Simple adult check (multiplication question) to protect parent settings
/// and keep children safely inside Kids Corner.
Future<bool> showKidsParentGate(
  BuildContext context, {
  String title = 'بوابة الأهل',
  String subtitle = 'أجب عن العملية الحسابية البسيطة للمتابعة:',
}) async {
  final random = Random();
  final a = random.nextInt(5) + 3; // 3..7
  final b = random.nextInt(5) + 2; // 2..6
  final expected = a * b;
  final controller = TextEditingController();
  String? error;

  final passed = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(subtitle, style: TextStyle(fontSize: 13.sp)),
                  SizedBox(height: 12.h),
                  Center(
                    child: Text(
                      '$a × $b = ؟',
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: 'اكتب الناتج',
                      errorText: error,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final parsed = int.tryParse(controller.text.trim());
                    if (parsed == expected) {
                      Navigator.pop(ctx, true);
                    } else {
                      setModalState(() => error = 'حاول مرة أخرى');
                    }
                  },
                  child: const Text('تأكيد'),
                ),
              ],
            ),
          );
        },
      );
    },
  );
  controller.dispose();
  return passed == true;
}
