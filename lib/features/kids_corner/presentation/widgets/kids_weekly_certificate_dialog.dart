import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class KidsWeeklyCertificateDialog extends StatefulWidget {
  const KidsWeeklyCertificateDialog({super.key});

  @override
  State<KidsWeeklyCertificateDialog> createState() =>
      _KidsWeeklyCertificateDialogState();
}

class _KidsWeeklyCertificateDialogState
    extends State<KidsWeeklyCertificateDialog> {
  final GlobalKey _repaintKey = GlobalKey();
  bool _sharing = false;

  Future<void> _shareCertificate() async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.png,
      ))?.buffer.asUint8List();
      if (bytes == null) return;

      final dir = await getTemporaryDirectory();
      final file = File(
        p.join(
          dir.path,
          'mohtadon_kids_certificate_${DateTime.now().millisecondsSinceEpoch}.png',
        ),
      );
      await file.writeAsBytes(bytes, flush: true);

      final childName = di<KidsCornerService>().state.value.childName;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text:
              'شهادة فخر وتقدير للبطل $childName من ركن الأطفال في تطبيق مهتدون 🌟',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر مشاركة الشهادة حالياً')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = di<KidsCornerService>().state.value;
    final highlights = state.weeklyHighlights.isNotEmpty
        ? state.weeklyHighlights.take(5).toList()
        : const ['مستعد لبدء رحلة جميلة من الأذكار والقصص والأخلاق الطيبة!'];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(18.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'بطاقة تهنئة للأهل',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              RepaintBoundary(
                key: _repaintKey,
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFFBF0), Color(0xFFEAF7F9)],
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppColorManager.primary,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Text('🏆✨', style: TextStyle(fontSize: 40.sp)),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'فخورون بك يا ${state.childName}!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColorManager.primary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'أشياء جميلة قام بها هذا الأسبوع (امدحوه على سلوكه الجميل 💛):',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      ...highlights.map(
                        (item) => Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('⭐ '),
                              Expanded(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColorManager.deepTealText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Divider(color: AppColorManager.primary.withOpacity(0.3)),
                      SizedBox(height: 6.h),
                      Text(
                        'ركن الأطفال • تطبيق مهتدون (${state.stars} نجمة • ${state.activeDaysCount} أيام إنجاز)',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColorManager.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              SizedBox(
                height: 48.h,
                child: ElevatedButton.icon(
                  onPressed: _sharing ? null : _shareCertificate,
                  icon: const Icon(Icons.share_rounded),
                  label: Text(
                    _sharing ? 'جاري التجهيز...' : 'مشاركة شهادة التهنئة كصورة',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
