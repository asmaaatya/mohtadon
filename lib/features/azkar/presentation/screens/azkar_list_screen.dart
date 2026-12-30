import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';
import 'package:mohtadon/features/azkar/data/services/azkar_audio_service.dart';
import 'package:mohtadon/features/azkar/presentation/bloc/azkar_bloc.dart';
import 'package:mohtadon/features/azkar/presentation/screens/azkar_details_screen.dart';
import 'package:mohtadon/features/azkar/presentation/widgets/azkar_islamic_background.dart';
import 'package:mohtadon/features/sebha/sebha.dart';

class AzkarListScreen extends StatefulWidget {
  const AzkarListScreen({super.key});

  @override
  State<AzkarListScreen> createState() => _AzkarListScreenState();
}

class _AzkarListScreenState extends State<AzkarListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;
  bool _openingGroup = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCuratedGroup(
    BuildContext context, {
    required AzkarAudioGroup group,
    AzkarSlot? slot,
  }) async {
    if (_openingGroup) return;
    _openingGroup = true;
    try {
      final category = await AzkarCategoryModel.loadCuratedGroup(group);
      if (!context.mounted) return;
      await _pushSmooth(
        context,
        AzkarDetailsScreen(
          category: category,
          contextSlot: slot,
          customTitle: AzkarAudioCatalog.titleForGroup(group),
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح هذا الورد حالياً')),
        );
      }
    } finally {
      _openingGroup = false;
    }
  }

  Future<void> _pushSmooth(BuildContext context, Widget screen) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionDuration: const Duration(milliseconds: 350),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark
        ? AppColorManager.primaryLight
        : AppColorManager.primary;
    final habits = di<DailyHabitsService>();

    return BlocProvider(
      create: (_) => AzkarBloc()..add(const AzkarLoaded()),
      child: Builder(
        builder: (context) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: AppBar(
                title: _showSearch
                    ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: Colors.white,
                        decoration: const InputDecoration(
                          hintText: 'ابحث في أبواب حصن المسلم...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: (q) =>
                            context.read<AzkarBloc>().add(AzkarSearched(q)),
                      )
                    : const Text('الأذكار'),
                actions: [
                  IconButton(
                    tooltip: _showSearch ? 'إغلاق البحث' : 'بحث في الأذكار',
                    icon: Icon(_showSearch ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          context.read<AzkarBloc>().add(
                            const AzkarSearched(''),
                          );
                        }
                      });
                    },
                  ),
                ],
              ),
              body: AzkarIslamicBackground(
                child: BlocBuilder<AzkarBloc, AzkarState>(
                  builder: (context, state) {
                    final isSearching = state.searchQuery.isNotEmpty;

                    return CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        if (!isSearching)
                          SliverToBoxAdapter(
                            child: ValueListenableBuilder<DailyHabitsState>(
                              valueListenable: habits.state,
                              builder: (context, habitsState, _) {
                                final doneDailySlots = [
                                  habitsState.morningDone,
                                  habitsState.eveningDone,
                                  habitsState.sleepDone,
                                ].where((d) => d).length;

                                return Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    16.w,
                                    16.h,
                                    16.w,
                                    8.h,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Mohtadon Brand Teal Hero Banner
                                      Container(
                                        padding: EdgeInsets.all(20.w),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppColorManager.primary,
                                              AppColorManager.primaryLight,
                                            ],
                                            begin:
                                                AlignmentDirectional.topStart,
                                            end: AlignmentDirectional.bottomEnd,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20.r,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColorManager.primary
                                                  .withOpacity(0.24),
                                              blurRadius: 16.r,
                                              offset: Offset(0, 6.h),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'اذكر الله بقلب حاضر',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 20.sp,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 10.w,
                                                    vertical: 4.h,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white
                                                        .withOpacity(0.2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          14.r,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    '$doneDailySlots / 3 اليوم',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12.sp,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 6.h),
                                            Text(
                                              'اختر وردك وابدأ العد بهدوء مع إمكانية الاستماع أوفلاين',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.92,
                                                ),
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                            SizedBox(height: 12.h),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                              child: LinearProgressIndicator(
                                                value: doneDailySlots / 3,
                                                minHeight: 6.h,
                                                backgroundColor: Colors.white
                                                    .withOpacity(0.24),
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 18.h),

                                      // 1. Morning Azkar
                                      _AzkarHeroCard(
                                        title: 'أذكار الصباح',
                                        subtitle: 'بداية مطمئنة لليوم',
                                        icon: Icons.wb_sunny_outlined,
                                        accentColor: AppColorManager.primary,
                                        audioGroup: AzkarAudioGroup.morning,
                                        isDoneToday: habitsState.morningDone,
                                        onTap: () => _openCuratedGroup(
                                          context,
                                          group: AzkarAudioGroup.morning,
                                          slot: AzkarSlot.morning,
                                        ),
                                      ),
                                      SizedBox(height: 12.h),

                                      // 2. Evening Azkar
                                      _AzkarHeroCard(
                                        title: 'أذكار المساء',
                                        subtitle: 'سكينة قبل ختام اليوم',
                                        icon: Icons.nightlight_outlined,
                                        accentColor:
                                            AppColorManager.tafseerAccent,
                                        audioGroup: AzkarAudioGroup.evening,
                                        isDoneToday: habitsState.eveningDone,
                                        onTap: () => _openCuratedGroup(
                                          context,
                                          group: AzkarAudioGroup.evening,
                                          slot: AzkarSlot.evening,
                                        ),
                                      ),
                                      SizedBox(height: 12.h),

                                      // 3. Sleep Azkar
                                      _AzkarHeroCard(
                                        title: 'أذكار النوم',
                                        subtitle: 'حصن قبل المنام',
                                        icon: Icons.bedtime_outlined,
                                        accentColor:
                                            AppColorManager.primaryDark,
                                        audioGroup: AzkarAudioGroup.sleep,
                                        isDoneToday: habitsState.sleepDone,
                                        onTap: () => _openCuratedGroup(
                                          context,
                                          group: AzkarAudioGroup.sleep,
                                          slot: AzkarSlot.sleep,
                                        ),
                                      ),
                                      SizedBox(height: 12.h),

                                      // 4. Post-Prayer Azkar
                                      _AzkarHeroCard(
                                        title: 'أذكار بعد الصلاة',
                                        subtitle: 'ختام الصلوات المكتوبة',
                                        icon: Icons.mosque_outlined,
                                        accentColor:
                                            AppColorManager.hadithAccent,
                                        audioGroup: AzkarAudioGroup.postPrayer,
                                        onTap: () => _openCuratedGroup(
                                          context,
                                          group: AzkarAudioGroup.postPrayer,
                                        ),
                                      ),
                                      SizedBox(height: 12.h),

                                      // 5. Electronic Misbaha
                                      _AzkarHeroCard(
                                        title: 'المسبحة الإلكترونية',
                                        subtitle: 'تسبيح حر بدون قيود',
                                        icon: Icons.touch_app_outlined,
                                        accentColor:
                                            AppColorManager.moshafAccent,
                                        onTap: () => _pushSmooth(
                                          context,
                                          const SebhaScreen(),
                                        ),
                                      ),
                                      SizedBox(height: 22.h),

                                      // Section Header for full Hisn Al-Muslim
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.menu_book_rounded,
                                            color: accent,
                                            size: 20.sp,
                                          ),
                                          SizedBox(width: 8.w),
                                          Text(
                                            'باقي أبواب حصن المسلم',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppColorManager.darkText
                                                  : AppColorManager
                                                        .deepTealText,
                                            ),
                                          ),
                                          const Spacer(),
                                          if (state.allCategories.isNotEmpty)
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 10.w,
                                                vertical: 3.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: accent.withOpacity(0.12),
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                              ),
                                              child: Text(
                                                '${state.allCategories.length} باب',
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  color: accent,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      SizedBox(height: 8.h),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),

                        if (state.isLoading)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 28.h),
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                          )
                        else if (state.errorMessage != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.all(24.w),
                              child: Center(child: Text(state.errorMessage!)),
                            ),
                          )
                        else if (state.filteredCategories.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.all(32.w),
                              child: const Center(
                                child: Text('لا توجد نتائج مطابقة'),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                            sliver: SliverList.separated(
                              itemCount: state.filteredCategories.length,
                              separatorBuilder: (_, _) =>
                                  SizedBox(height: 10.h),
                              itemBuilder: (context, index) {
                                final item = state.filteredCategories[index];
                                return Card(
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                    side: BorderSide(
                                      color: primary.withOpacity(0.14),
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 6.h,
                                    ),
                                    leading: CircleAvatar(
                                      backgroundColor: accent.withOpacity(0.12),
                                      foregroundColor: accent,
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      item.category,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${item.items.length} ذكر',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: isDark
                                            ? Colors.white60
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                    trailing: Icon(
                                      Icons.chevron_left_rounded,
                                      size: 20.sp,
                                      color: accent,
                                    ),
                                    onTap: () => _pushSmooth(
                                      context,
                                      AzkarDetailsScreen(category: item),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AzkarHeroCard extends StatelessWidget {
  const _AzkarHeroCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.audioGroup,
    this.isDoneToday = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final AzkarAudioGroup? audioGroup;
  final bool isDoneToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeColor = isDoneToday ? AppColorManager.success : accentColor;
    final iconTint = isDark ? AppColorManager.primaryLight : accentColor;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withOpacity(isDark ? 0.12 : 0.08),
            blurRadius: 14.r,
            offset: Offset(0, 5.h),
          ),
        ],
        border: Border.all(
          color: isDoneToday
              ? AppColorManager.success.withOpacity(0.5)
              : AppColorManager.primary.withOpacity(isDark ? 0.24 : 0.14),
          width: isDoneToday ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18.r),
          highlightColor: badgeColor.withOpacity(0.05),
          splashColor: badgeColor.withOpacity(0.10),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Row(
              children: [
                Container(
                  width: 52.w,
                  height: 52.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [badgeColor, badgeColor.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: badgeColor.withOpacity(0.28),
                        blurRadius: 10.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Icon(
                    isDoneToday ? Icons.check_rounded : icon,
                    color: Colors.white,
                    size: 26.sp,
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: TextStyle(
                                color: isDark
                                    ? AppColorManager.darkText
                                    : AppColorManager.deepTealText,
                                fontSize: 17.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (isDoneToday) ...[
                            SizedBox(width: 6.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColorManager.success.withOpacity(
                                  0.14,
                                ),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                'تم اليوم',
                                style: TextStyle(
                                  color: AppColorManager.success,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: isDark
                              ? Colors.white60
                              : AppColorManager.subtitleTealText,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                if (audioGroup != null)
                  _GroupAudioDownloadButton(group: audioGroup!),
                SizedBox(width: 4.w),
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: iconTint.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 19.sp,
                    color: iconTint,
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

class _GroupAudioDownloadButton extends StatefulWidget {
  const _GroupAudioDownloadButton({required this.group});

  final AzkarAudioGroup group;

  @override
  State<_GroupAudioDownloadButton> createState() =>
      _GroupAudioDownloadButtonState();
}

class _GroupAudioDownloadButtonState extends State<_GroupAudioDownloadButton> {
  double? _progress;
  bool _isDownloaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshStatus());
  }

  Future<void> _refreshStatus() async {
    final downloaded = await AzkarAudioService.areAllDownloaded(
      AzkarAudioCatalog.available(widget.group),
    );
    if (mounted) setState(() => _isDownloaded = downloaded);
  }

  Future<void> _download() async {
    if (_progress != null) return;
    final urls = AzkarAudioCatalog.available(widget.group);
    if (urls.isEmpty) return;

    setState(() => _progress = 0);
    try {
      for (var i = 0; i < urls.length; i++) {
        await AzkarAudioService.download(urls[i]);
        if (mounted) setState(() => _progress = (i + 1) / urls.length);
      }
      if (mounted) setState(() => _isDownloaded = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحميل المجموعة الصوتية كاملة')),
        );
      }
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark
        ? AppColorManager.primaryLight
        : AppColorManager.primary;

    if (_progress != null) {
      return SizedBox(
        width: 34.w,
        height: 34.w,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: CircularProgressIndicator(
            value: _progress,
            strokeWidth: 2.6,
            color: accent,
          ),
        ),
      );
    }
    return IconButton(
      tooltip: _isDownloaded
          ? 'تم تحميل صوت المجموعة كاملة'
          : 'تحميل صوت المجموعة أوفلاين',
      onPressed: _isDownloaded ? null : _download,
      icon: Icon(
        _isDownloaded ? Icons.check_circle_rounded : Icons.download_rounded,
        color: _isDownloaded ? AppColorManager.success : accent,
        size: 21.sp,
      ),
    );
  }
}
