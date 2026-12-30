import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/features/hadith/data/models/hadith_models.dart';
import 'package:mohtadon/features/hadith/presentation/bloc/hadith_bloc.dart';
import 'package:share_plus/share_plus.dart';

class HadithListScreen extends StatelessWidget {
  const HadithListScreen({
    super.key,
    required this.book,
    required this.chapter,
  });

  final HadithBookInfo book;
  final HadithChapterModel chapter;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return BlocProvider(
      create: (_) => HadithBloc()
        ..add(
          HadithChapterItemsRequested(
            bookSlug: book.slug,
            chapterNumber: chapter.chapterNumber,
          ),
        ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: Text(chapter.chapterArabic)),
          body: BlocBuilder<HadithBloc, HadithState>(
            builder: (context, state) {
              if (state.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.errorMessage != null) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.errorMessage!, textAlign: TextAlign.center),
                        SizedBox(height: 14.h),
                        ElevatedButton(
                          onPressed: () => context.read<HadithBloc>().add(
                            HadithChapterItemsRequested(
                              bookSlug: book.slug,
                              chapterNumber: chapter.chapterNumber,
                            ),
                          ),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (state.filteredHadiths.isEmpty) {
                return const Center(child: Text('لا توجد أحاديث في هذا الباب'));
              }

              return ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: state.filteredHadiths.length,
                separatorBuilder: (_, _) => SizedBox(height: 14.h),
                itemBuilder: (context, index) {
                  final hadith = state.filteredHadiths[index];
                  return Container(
                    padding: EdgeInsets.all(18.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: primary.withOpacity(0.16)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            if (hadith.hadithNumber.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Text(
                                  'حديث رقم ${hadith.hadithNumber}',
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'نسخ',
                              icon: Icon(Icons.copy_rounded, size: 19.sp),
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: hadith.hadithArabic),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ الحديث'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'مشاركة',
                              icon: Icon(Icons.share_rounded, size: 19.sp),
                              onPressed: () async {
                                await SharePlus.instance.share(
                                  ShareParams(
                                    text:
                                        '${book.arabicName} - ${chapter.chapterArabic}\n\n${hadith.hadithArabic}',
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          hadith.hadithArabic,
                          textAlign: TextAlign.justify,
                          style: GoogleFonts.amiri(
                            fontSize: 21.sp,
                            height: 1.9,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
