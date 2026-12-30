import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/quran/presentation/bloc/quran_bloc.dart';
import 'package:mohtadon/features/quran/presentation/screens/khatma_screen.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_mushaf_screen.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_search_screen.dart';
import 'package:mohtadon/features/quran/presentation/screens/quran_tabs_screen.dart';
import 'package:mohtadon/features/quran/presentation/widgets/daily_wird_card.dart';
import 'package:mohtadon/features/tafseer/tafseer.dart';

class QuranOptionsScreen extends StatelessWidget {
  const QuranOptionsScreen({super.key, required this.onOpenReciters});

  final VoidCallback onOpenReciters;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return BlocProvider(
      create: (_) => QuranBloc()..add(const QuranInitialized()),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('القرآن الكريم'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                tooltip: 'بحث في القرآن',
                icon: const Icon(Icons.search_rounded),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const QuranSearchScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: BlocBuilder<QuranBloc, QuranState>(
            builder: (context, state) {
              return SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Continue Reading Card
                    InkWell(
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuranMushafScreen(
                              initialPage: state.lastReadPage,
                            ),
                          ),
                        );
                        if (!context.mounted) return;
                        context.read<QuranBloc>().add(
                          const QuranLocalDataRefreshed(),
                        );
                      },
                      borderRadius: BorderRadius.circular(22.r),
                      child: Container(
                        padding: EdgeInsets.all(22.w),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primary, primary.withOpacity(0.82)],
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                          ),
                          borderRadius: BorderRadius.circular(22.r),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withOpacity(0.28),
                              blurRadius: 16.r,
                              offset: Offset(0, 8.h),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Icon(
                                Icons.menu_book_rounded,
                                color: Colors.white,
                                size: 32.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'متابعة القراءة',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.88),
                                      fontSize: 13.sp,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'صفحة ${state.lastReadPage}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    const DailyWirdCard(),
                    SizedBox(height: 16.h),
                    _OptionCard(
                      title: 'الورد اليومي والختمة',
                      subtitle: 'تخطيط الختمة، متابعة السلسلة اليومية والتذكير',
                      icon: Icons.track_changes_rounded,
                      color: AppColorManager.hadithAccent,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KhatmaScreen(),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 14.h),
                    _OptionCard(
                      title: 'المصحف الشريف',
                      subtitle: 'تصفح السور (114 سورة) والصفحات المحفوظة',
                      icon: Icons.auto_stories_rounded,
                      color: primary,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const QuranTabsScreen(),
                          ),
                        );
                        if (!context.mounted) return;
                        context.read<QuranBloc>().add(
                          const QuranLocalDataRefreshed(),
                        );
                      },
                    ),
                    SizedBox(height: 14.h),
                    _OptionCard(
                      title: 'القرّاء والاستماع',
                      subtitle: 'استمع لتلاوات عطرة لأشهر قراء العالم الإسلامي',
                      icon: Icons.headphones_rounded,
                      color: AppColorManager.moshafAccent,
                      onTap: onOpenReciters,
                    ),
                    SizedBox(height: 14.h),
                    _OptionCard(
                      title: 'التفسير الميسّر',
                      subtitle: 'تفسير واضح وميسر لكل آية من القرآن الكريم',
                      icon: Icons.chrome_reader_mode_rounded,
                      color: AppColorManager.tafseerAccent,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const TafseerSurahListScreen(),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 14.h),
                    _OptionCard(
                      title: 'البحث في القرآن',
                      subtitle:
                          'ابحث عن أي كلمة أو آية للانتقال لصفحتها مباشرة',
                      icon: Icons.manage_search_rounded,
                      color: AppColorManager.duaaAccent,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const QuranSearchScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: color.withOpacity(0.18)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(icon, color: color, size: 28.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: color),
          ],
        ),
      ),
    );
  }
}
