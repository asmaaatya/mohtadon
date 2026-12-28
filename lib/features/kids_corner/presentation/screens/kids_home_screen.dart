import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/kids_corner/presentation/screens/kids_album_steps_screen.dart';
import 'package:mohtadon/features/kids_corner/presentation/screens/kids_azkar_screen.dart';
import 'package:mohtadon/features/kids_corner/presentation/screens/kids_games_screen.dart';
import 'package:mohtadon/features/kids_corner/presentation/screens/kids_prayer_screen.dart';
import 'package:mohtadon/features/kids_corner/presentation/screens/kids_quran_screen.dart';
import 'package:mohtadon/features/kids_corner/presentation/screens/kids_stories_screen.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_parent_gate_dialog.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_weekly_certificate_dialog.dart';

class KidsHomeScreen extends StatelessWidget {
  const KidsHomeScreen({super.key});

  Future<void> _openParentCertificate(BuildContext context) async {
    final ok = await showKidsParentGate(
      context,
      title: 'شهادة الأهل الأسبوعية',
      subtitle: 'للأهل فقط — أجب لفتح ملخص إنجازات الطفل الأسبوعي:',
    );
    if (!ok || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => const KidsWeeklyCertificateDialog(),
    );
  }

  Future<void> _editChildName(BuildContext context) async {
    final ok = await showKidsParentGate(
      context,
      title: 'اسم البطل الصغير',
      subtitle: 'للأهل فقط — أجب لتعديل اسم الطفل:',
    );
    if (!ok || !context.mounted) return;

    final service = di<KidsCornerService>();
    final controller = TextEditingController(
      text: service.state.value.childName,
    );
    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('اسم الطفل'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'مثلاً: عمر أو سلمى'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (newName != null) {
      await service.setChildName(newName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = di<KidsCornerService>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: AppColorManager.primary,
          title: const Text('ركن الأطفال ✨'),
          actions: [
            IconButton(
              tooltip: 'تعديل اسم الطفل (للأهل)',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editChildName(context),
            ),
            IconButton(
              tooltip: 'شهادة الأهل الأسبوعية',
              icon: const Icon(Icons.workspace_premium_rounded),
              onPressed: () => _openParentCertificate(context),
            ),
          ],
        ),
        body: ValueListenableBuilder<KidsCornerState>(
          valueListenable: service.state,
          builder: (context, state, _) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Warm Welcome + Stars Hero Card
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF148BA1), Color(0xFF2EC4B6)],
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                      ),
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColorManager.primary.withOpacity(0.26),
                          blurRadius: 16.r,
                          offset: Offset(0, 6.h),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'أهلاً يا ${state.childName}! 👋',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                'هيا نجمع نجوماً حلوة بالذكر والقصص والألعاب!',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.92),
                                  fontSize: 13.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(18.r),
                          ),
                          child: Column(
                            children: [
                              Text('⭐', style: TextStyle(fontSize: 24.sp)),
                              Text(
                                '${state.stars}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'نجمة',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // 6 Big Kid-Friendly Tiles (Prayers, Quran, Azkar, Stories, Album, Games)
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 14.w,
                    mainAxisSpacing: 14.h,
                    childAspectRatio: 0.96,
                    children: [
                      _KidsSectionCard(
                        emoji: '🕌',
                        title: 'صلواتي اليوم',
                        subtitle:
                            '${state.todayCompletedPrayers.length} / 5 صلوات اليوم ⭐',
                        color: const Color(0xFF148BA1),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KidsPrayerScreen(),
                          ),
                        ),
                      ),
                      _KidsSectionCard(
                        emoji: '📖',
                        title: 'قرآني الصغير',
                        subtitle: state.todayQuranAyatCount > 0
                            ? 'قرأت ${state.todayQuranAyatCount} آية اليوم 🌟'
                            : 'سور قصيرة وورد القرآن',
                        color: const Color(0xFF2EC4B6),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KidsQuranScreen(),
                          ),
                        ),
                      ),
                      _KidsSectionCard(
                        emoji: '🎤',
                        title: 'أذكاري بصوتي',
                        subtitle: 'اسمع وسجّل ذكرك وخد نجمة',
                        color: const Color(0xFFE68A3E),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KidsAzkarScreen(),
                          ),
                        ),
                      ),
                      _KidsSectionCard(
                        emoji: '📚',
                        title: 'قصصي الحلوة',
                        subtitle: 'قصص أنبياء ولماذا؟ تفاعلية',
                        color: const Color(0xFF39A978),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KidsStoriesScreen(),
                          ),
                        ),
                      ),
                      _KidsSectionCard(
                        emoji: '🌈',
                        title: 'خطواتي وألبومي',
                        subtitle: 'خطوات صغيرة وألبوم السماء',
                        color: const Color(0xFF2B8CBE),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KidsAlbumStepsScreen(),
                          ),
                        ),
                      ),
                      _KidsSectionCard(
                        emoji: '🧩',
                        title: 'ألعاب بتعلّم',
                        subtitle: 'توصيل • وضوء • أسماء الله',
                        color: const Color(0xFF5C6BC0),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const KidsGamesScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  // Parent Appreciation Card Banner
                  InkWell(
                    onTap: () => _openParentCertificate(context),
                    borderRadius: BorderRadius.circular(18.r),
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: Colors.amber.shade400.withOpacity(0.6),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text('🏆', style: TextStyle(fontSize: 32.sp)),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'شهادة التهنئة الأسبوعية للأهل',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColorManager.deepTealText,
                                  ),
                                ),
                                Text(
                                  'شوفوا ${state.childName} عمل إيه حلو الأسبوع ده وشاركوا الشهادة',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.lock_outline_rounded,
                            color: Colors.amber.shade800,
                            size: 20.sp,
                          ),
                        ],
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

class _KidsSectionCard extends StatelessWidget {
  const _KidsSectionCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: color.withOpacity(0.32), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 12.r,
              offset: Offset(0, 5.h),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64.w,
              height: 64.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                shape: BoxShape.circle,
              ),
              child: Text(emoji, style: TextStyle(fontSize: 34.sp)),
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColorManager.deepTealText,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
