import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/bloc/theme_bloc.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/features/fasting/fasting.dart';
import 'package:mohtadon/features/hijri_calendar/hijri_calendar.dart';
import 'package:mohtadon/features/kids_corner/kids_corner.dart';
import 'package:mohtadon/features/names_of_allah/names_of_allah.dart';
import 'package:mohtadon/features/prayer_tracker/prayer_tracker.dart';
import 'package:mohtadon/features/qibla/qibla.dart';
import 'package:mohtadon/features/sebha/sebha.dart';
import 'package:mohtadon/features/shehada/shehada.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح البث المباشر حالياً')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final items = <_MoreItem>[
      _MoreItem(
        title: 'القبلة',
        subtitle: 'تحديد اتجاه القبلة الشريفة',
        icon: Icons.explore_rounded,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const QiblaScreen())),
      ),
      _MoreItem(
        title: 'أسماء الله الحسنى',
        subtitle: 'أسماء الله ومعانيها',
        icon: Icons.auto_awesome_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const NamesOfAllahScreen()),
        ),
      ),
      _MoreItem(
        title: 'السبحة',
        subtitle: 'عداد التسبيح والاستغفار',
        icon: Icons.fingerprint_rounded,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const SebhaScreen())),
      ),
      _MoreItem(
        title: 'الشهادة',
        subtitle: 'الشهادتان بالعربية والإنجليزية',
        icon: Icons.mosque_rounded,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const ShehadaScreen())),
      ),
      _MoreItem(
        title: 'الصيام',
        subtitle: 'متابعة الصيام والقضاء والأيام الفاضلة',
        icon: Icons.nights_stay_rounded,
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const FastingScreen())),
      ),
      _MoreItem(
        title: 'التقويم الهجري',
        subtitle: 'التاريخ الهجري والميلادي',
        icon: Icons.calendar_month_rounded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const HijriCalendarScreen()),
        ),
      ),
      _MoreItem(
        title: 'التنبيهات والسفر',
        subtitle: 'تخصيص صوت كل صلاة ووضع السفر',
        icon: Icons.notifications_active_outlined,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PrayerSettingsScreen()),
        ),
      ),
      _MoreItem(
        title: 'مشاركة بالأجر',
        subtitle: 'شارك تطبيق مهتدون مع من تحب',
        icon: Icons.share_rounded,
        onTap: () async {
          await SharePlus.instance.share(
            ShareParams(text: AppConstants.appShareText),
          );
        },
      ),
      _MoreItem(
        title: 'مكة لايف',
        subtitle: 'البث المباشر من المسجد الحرام',
        icon: Icons.live_tv_rounded,
        onTap: () => _openUrl(context, AppConstants.makkahLiveUrl),
      ),
      _MoreItem(
        title: 'المدينة لايف',
        subtitle: 'البث المباشر من المسجد النبوي',
        icon: Icons.ondemand_video_rounded,
        onTap: () => _openUrl(context, AppConstants.madinahLiveUrl),
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('المزيد'),
          actions: [
            BlocBuilder<ThemeBloc, ThemeState>(
              builder: (context, state) {
                return IconButton(
                  tooltip: state.isDark ? 'الوضع النهاري' : 'الوضع الليلي',
                  icon: Icon(
                    state.isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                  onPressed: () {
                    context.read<ThemeBloc>().add(const ThemeToggled());
                  },
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Opt-in Kids Corner Toggle Card (keeps adult identity clean!)
              ValueListenableBuilder<KidsCornerState>(
                valueListenable: di<KidsCornerService>().state,
                builder: (context, kidsState, _) {
                  return Container(
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: kidsState.isEnabled
                            ? primary.withOpacity(0.45)
                            : primary.withOpacity(0.16),
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('ركن الأطفال ✨'),
                          subtitle: const Text(
                            'قسم منفصل وآمن للأذكار بالصوت والقصص والألعاب',
                          ),
                          secondary: Icon(
                            Icons.child_care_rounded,
                            color: primary,
                          ),
                          value: kidsState.isEnabled,
                          activeThumbColor: primary,
                          onChanged: di<KidsCornerService>().setEnabled,
                        ),
                        if (kidsState.isEnabled)
                          Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 14.h),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const KidsHomeScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.auto_awesome_rounded),
                                label: Text(
                                  'دخول ركن الأطفال (${kidsState.stars} ⭐)',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 1.15,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.circular(18.r),
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: primary.withOpacity(0.16)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(item.icon, color: primary, size: 28.sp),
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            item.subtitle,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreItem {
  const _MoreItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
}
