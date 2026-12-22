import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/services/ayah_notes_service.dart';
import 'package:mohtadon/core/services/quran_database_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/quran/presentation/widgets/ayah_share_card_dialog.dart';
import 'package:share_plus/share_plus.dart';

class AyahInspectorSheet extends StatefulWidget {
  const AyahInspectorSheet({super.key, required this.aya});

  final QuranAyaModel aya;

  @override
  State<AyahInspectorSheet> createState() => _AyahInspectorSheetState();
}

class _AyahInspectorSheetState extends State<AyahInspectorSheet> {
  final TextEditingController _noteController = TextEditingController();
  String? _tafseer;
  bool _loadingTafseer = true;
  bool _hasExistingNote = false;

  String get _cleanAyaText => widget.aya.ayaText
      .replaceAll(RegExp(r'[\u0660-\u0669\u06F0-\u06F9]+$'), '')
      .trim();

  @override
  void initState() {
    super.initState();
    final existing = di<AyahNotesService>().getNote(
      widget.aya.sora,
      widget.aya.ayaNo,
    );
    if (existing != null) {
      _noteController.text = existing.note;
      _hasExistingNote = true;
    }
    unawaited(_loadTafseer());
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadTafseer() async {
    final text = await di<AyahNotesService>().getTafseer(
      widget.aya.sora,
      widget.aya.ayaNo,
    );
    if (!mounted) return;
    setState(() {
      _tafseer = text;
      _loadingTafseer = false;
    });
  }

  Future<void> _saveNote() async {
    await di<AyahNotesService>().saveNote(
      sura: widget.aya.sora,
      aya: widget.aya.ayaNo,
      soraNameAr: widget.aya.soraNameAr,
      page: widget.aya.page,
      ayaText: _cleanAyaText,
      noteText: _noteController.text,
    );
    if (!mounted) return;
    setState(() => _hasExistingNote = _noteController.text.trim().isNotEmpty);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColorManager.success,
        content: Text(
          _hasExistingNote ? 'تم حفظ ملاحظتك على الآية ✓' : 'تم حذف الملاحظة',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              ),
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
                children: [
                  Center(
                    child: Container(
                      width: 44.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // Header badge
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          'سورة ${widget.aya.soraNameAr} • الآية ${widget.aya.ayaNo}',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'صفحة ${widget.aya.page}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),

                  // Ayah Card
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: primary.withOpacity(0.2)),
                    ),
                    child: Text(
                      '﴿$_cleanAyaText﴾',
                      textAlign: TextAlign.justify,
                      style: GoogleFonts.amiri(
                        fontSize: 23.sp,
                        fontWeight: FontWeight.bold,
                        height: 1.9,
                        color: primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),

                  // Quick Action Buttons (Copy • Share Text • Share Image Card)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text:
                                    '﴿$_cleanAyaText﴾ — سورة ${widget.aya.soraNameAr} (${widget.aya.ayaNo})',
                              ),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم نسخ الآية'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                          icon: Icon(Icons.copy_rounded, size: 17.sp),
                          label: const Text('نسخ'),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await SharePlus.instance.share(
                              ShareParams(
                                text:
                                    '﴿$_cleanAyaText﴾\nسورة ${widget.aya.soraNameAr} - الآية ${widget.aya.ayaNo}\n\nالتفسير الميسّر:\n${_tafseer ?? ''}',
                              ),
                            );
                          },
                          icon: Icon(Icons.share_rounded, size: 17.sp),
                          label: const Text('مشاركة'),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            showDialog<void>(
                              context: context,
                              builder: (_) => AyahShareCardDialog(
                                soraNameAr: widget.aya.soraNameAr,
                                ayaNo: widget.aya.ayaNo,
                                ayaText: _cleanAyaText,
                                tafseerText: _tafseer ?? '',
                              ),
                            );
                          },
                          icon: Icon(Icons.image_outlined, size: 17.sp),
                          label: const Text('بطاقة'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),

                  // Instant Offline Tafseer Al-Muyassar
                  Text(
                    'التفسير الميسّر',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: primary.withOpacity(0.14)),
                    ),
                    child: _loadingTafseer
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : Text(
                            _tafseer ?? '',
                            textAlign: TextAlign.justify,
                            style: TextStyle(fontSize: 14.sp, height: 1.75),
                          ),
                  ),
                  SizedBox(height: 18.h),

                  // Personal Tadabbur / Reflection Note
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ملاحظتي وتدبّري على الآية',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                      if (_hasExistingNote)
                        TextButton.icon(
                          onPressed: () async {
                            _noteController.clear();
                            await _saveNote();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColorManager.error,
                          ),
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('حذف'),
                        ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'اكتب خاطرة أو فائدة تدبّرية لحفظها هنا...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide(color: primary.withOpacity(0.2)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.r),
                        borderSide: BorderSide(color: primary.withOpacity(0.2)),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  SizedBox(
                    height: 46.h,
                    child: ElevatedButton.icon(
                      onPressed: _saveNote,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('حفظ الملاحظة'),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
