import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class _CardStyle {
  const _CardStyle({
    required this.name,
    required this.bgStart,
    required this.bgEnd,
    required this.textColor,
    required this.accentColor,
  });

  final String name;
  final Color bgStart;
  final Color bgEnd;
  final Color textColor;
  final Color accentColor;
}

class AyahShareCardDialog extends StatefulWidget {
  const AyahShareCardDialog({
    super.key,
    required this.soraNameAr,
    required this.ayaNo,
    required this.ayaText,
    this.tafseerText = '',
  });

  final String soraNameAr;
  final int ayaNo;
  final String ayaText;
  final String tafseerText;

  @override
  State<AyahShareCardDialog> createState() => _AyahShareCardDialogState();
}

class _AyahShareCardDialogState extends State<AyahShareCardDialog> {
  static const List<_CardStyle> _styles = [
    _CardStyle(
      name: 'مهتدون',
      bgStart: AppColorManager.primary,
      bgEnd: AppColorManager.primaryDark,
      textColor: Colors.white,
      accentColor: Color(0xFFB8F2E6),
    ),
    _CardStyle(
      name: 'مصحف',
      bgStart: Color(0xFFFDF8EE),
      bgEnd: Color(0xFFF3E6CE),
      textColor: Color(0xFF1E433D),
      accentColor: AppColorManager.primary,
    ),
    _CardStyle(
      name: 'ليلي',
      bgStart: Color(0xFF152428),
      bgEnd: Color(0xFF0A1214),
      textColor: Color(0xFFF2F6F7),
      accentColor: AppColorManager.primaryLight,
    ),
  ];

  final GlobalKey _repaintKey = GlobalKey();
  int _selectedStyleIndex = 0;
  bool _includeTafseer = false;
  bool _isExporting = false;

  Future<void> _shareAsImage() async {
    setState(() => _isExporting = true);
    try {
      final boundary =
          _repaintKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final filePath = p.join(
        tempDir.path,
        'mohtadon_ayah_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text:
              '﴿${widget.ayaText}﴾ — سورة ${widget.soraNameAr} (${widget.ayaNo})\nعبر تطبيق مهتدون',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر إنشاء صورة الآية حالياً')),
      );
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _styles[_selectedStyleIndex];
    final primary = Theme.of(context).primaryColor;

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
                    'مشاركة الآية كبطاقة',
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
              SizedBox(height: 8.h),

              // Captured RepaintBoundary Card
              RepaintBoundary(
                key: _repaintKey,
                child: Container(
                  padding: EdgeInsets.all(22.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [style.bgStart, style.bgEnd],
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: style.accentColor.withOpacity(0.45),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: style.accentColor.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: style.accentColor.withOpacity(0.35),
                            ),
                          ),
                          child: Text(
                            'سورة ${widget.soraNameAr} • الآية ${widget.ayaNo}',
                            style: TextStyle(
                              color: style.accentColor,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 18.h),
                      Text(
                        '﴿${widget.ayaText}﴾',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.amiri(
                          color: style.textColor,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                          height: 1.9,
                        ),
                      ),
                      if (_includeTafseer && widget.tafseerText.isNotEmpty) ...[
                        SizedBox(height: 14.h),
                        Divider(color: style.accentColor.withOpacity(0.3)),
                        SizedBox(height: 8.h),
                        Text(
                          widget.tafseerText,
                          textAlign: TextAlign.center,
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: style.textColor.withOpacity(0.88),
                            fontSize: 12.sp,
                            height: 1.6,
                          ),
                        ),
                      ],
                      SizedBox(height: 18.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_stories_rounded,
                            color: style.accentColor,
                            size: 14.sp,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'تطبيق مهتدون',
                            style: TextStyle(
                              color: style.accentColor,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 14.h),

              // Theme selector chips
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_styles.length, (i) {
                  final s = _styles[i];
                  final selected = i == _selectedStyleIndex;
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: ChoiceChip(
                      label: Text(s.name),
                      selected: selected,
                      selectedColor: primary,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : null,
                        fontSize: 12.sp,
                      ),
                      onSelected: (_) =>
                          setState(() => _selectedStyleIndex = i),
                    ),
                  );
                }),
              ),
              if (widget.tafseerText.isNotEmpty)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'إظهار التفسير الميسّر في البطاقة',
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  value: _includeTafseer,
                  activeThumbColor: primary,
                  onChanged: (v) => setState(() => _includeTafseer = v),
                ),
              SizedBox(height: 10.h),
              SizedBox(
                height: 48.h,
                child: ElevatedButton.icon(
                  onPressed: _isExporting ? null : _shareAsImage,
                  icon: _isExporting
                      ? SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.share_rounded),
                  label: Text(
                    _isExporting ? 'جاري التجهيز...' : 'مشاركة البطاقة كصورة',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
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
