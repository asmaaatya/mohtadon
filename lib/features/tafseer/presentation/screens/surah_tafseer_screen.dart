import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/features/tafseer/data/models/tafseer_models.dart';
import 'package:mohtadon/features/tafseer/presentation/bloc/tafseer_bloc.dart';
import 'package:share_plus/share_plus.dart';

class SurahTafseerScreen extends StatelessWidget {
  const SurahTafseerScreen({super.key, required this.surah});

  final TafseerSurahModel surah;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return BlocProvider(
      create: (_) => TafseerBloc()..add(TafseerSurahRequested(surah)),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: Text('تفسير سورة ${surah.name}')),
          body: BlocBuilder<TafseerBloc, TafseerState>(
            builder: (context, state) {
              if (state.isLoadingTafseer) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.errorMessage != null) {
                return Center(child: Text(state.errorMessage!));
              }

              return ListView.separated(
                padding: EdgeInsets.all(16.w),
                itemCount: state.currentSurahTafseer.length,
                separatorBuilder: (_, _) => SizedBox(height: 14.h),
                itemBuilder: (context, index) {
                  final item = state.currentSurahTafseer[index];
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
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                'الآية ${item.ayahNumber}',
                                style: TextStyle(
                                  color: primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'نسخ',
                              icon: Icon(Icons.copy_rounded, size: 19.sp),
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(
                                    text:
                                        '﴿${item.ayahText}﴾\n\nالتفسير الميسّر:\n${item.tafseerText}',
                                  ),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ الآية والتفسير'),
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
                                        'سورة ${surah.name} - آية ${item.ayahNumber}\n﴿${item.ayahText}﴾\n\nالتفسير الميسّر:\n${item.tafseerText}',
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          '﴿${item.ayahText}﴾',
                          style: GoogleFonts.amiri(
                            fontSize: 22.sp,
                            height: 1.9,
                            color: primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Divider(height: 22.h, color: primary.withOpacity(0.15)),
                        Text(
                          item.tafseerText,
                          textAlign: TextAlign.justify,
                          style: TextStyle(fontSize: 15.sp, height: 1.75),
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
