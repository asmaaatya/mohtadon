import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/audio_player_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/core/widgets/app_shimmer.dart';
import 'package:mohtadon/features/radio/data/models/radio_station_model.dart';
import 'package:mohtadon/features/radio/presentation/bloc/radio_bloc.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _iconForCategory(RadioCategory category) => switch (category) {
    RadioCategory.all => Icons.radio_rounded,
    RadioCategory.recitations => Icons.record_voice_over_rounded,
    RadioCategory.quranRadio => Icons.podcasts_rounded,
    RadioCategory.tafseer => Icons.menu_book_rounded,
    RadioCategory.azkarAndRuqyah => Icons.auto_awesome_rounded,
    RadioCategory.seerahAndHadith => Icons.history_edu_rounded,
    RadioCategory.translations => Icons.translate_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColorManager.primaryLight : primary;
    final audioService = di<AudioPlayerService>();

    return BlocProvider(
      create: (_) => RadioBloc()..add(const RadioStationsRequested()),
      child: Builder(
        builder: (context) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: _showSearch
                    ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: Colors.white,
                        decoration: const InputDecoration(
                          hintText: 'ابحث عن قارئ أو إذاعة...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: (q) => context.read<RadioBloc>().add(
                          RadioStationsSearched(q),
                        ),
                      )
                    : const Text('راديو وتلاوات القرآن'),
                actions: [
                  IconButton(
                    icon: Icon(_showSearch ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          context.read<RadioBloc>().add(
                            const RadioStationsSearched(''),
                          );
                        }
                      });
                    },
                  ),
                ],
              ),
              body: BlocBuilder<RadioBloc, RadioState>(
                builder: (context, state) {
                  final bloc = context.read<RadioBloc>();

                  if (state.isLoading) {
                    return const _RadioLoadingShimmer();
                  }

                  if (state.errorMessage != null) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.radio_rounded,
                              size: 52.sp,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              state.errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton.icon(
                              onPressed: () => bloc.add(
                                const RadioStationsRequested(
                                  forceRefresh: true,
                                ),
                              ),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      // Category Chips Strip (All • Recitations • Quran Radio • Tafseer • Azkar • Seerah • Translations)
                      SizedBox(
                        height: 54.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 8.h,
                          ),
                          itemCount: RadioCategory.values.length,
                          separatorBuilder: (_, _) => SizedBox(width: 8.w),
                          itemBuilder: (context, index) {
                            final cat = RadioCategory.values[index];
                            final count = state.countForCategory(cat);
                            if (cat != RadioCategory.all && count == 0) {
                              return const SizedBox.shrink();
                            }
                            final selected = state.selectedCategory == cat;
                            return ChoiceChip(
                              avatar: Icon(
                                _iconForCategory(cat),
                                size: 16.sp,
                                color: selected ? Colors.white : accent,
                              ),
                              label: Text(
                                '${cat.arabicLabel} ($count)',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: selected ? Colors.white : null,
                                ),
                              ),
                              selected: selected,
                              selectedColor: primary,
                              backgroundColor: Theme.of(context).cardColor,
                              showCheckmark: false,
                              side: BorderSide(
                                color: selected
                                    ? primary
                                    : primary.withOpacity(0.18),
                              ),
                              onSelected: (_) =>
                                  bloc.add(RadioCategorySelected(cat)),
                            );
                          },
                        ),
                      ),

                      // Live Stream Error Banner (if connection dropped after retries)
                      ValueListenableBuilder<AppAudioState>(
                        valueListenable: audioService.state,
                        builder: (context, audioState, _) {
                          final err = audioState.errorMessage;
                          if (err == null || err.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Container(
                            margin: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 6.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColorManager.error.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: AppColorManager.error.withOpacity(0.4),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.wifi_off_rounded,
                                  color: AppColorManager.error,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    err,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: AppColorManager.error,
                                    ),
                                  ),
                                ),
                                if (audioState.currentTrack != null)
                                  TextButton(
                                    onPressed: () =>
                                        audioService.playSingleTrack(
                                          audioState.currentTrack!,
                                        ),
                                    child: const Text('إعادة'),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),

                      // Stations List
                      Expanded(
                        child: state.filteredStations.isEmpty
                            ? const Center(
                                child: Text(
                                  'لا توجد إذاعات مطابقة في هذا القسم',
                                ),
                              )
                            : ValueListenableBuilder<AppAudioState>(
                                valueListenable: audioService.state,
                                builder: (context, audioState, _) {
                                  return RefreshIndicator(
                                    color: primary,
                                    onRefresh: () {
                                      final completer = Completer<void>();
                                      bloc.add(
                                        RadioStationsRequested(
                                          forceRefresh: true,
                                          completer: completer,
                                        ),
                                      );
                                      return completer.future;
                                    },
                                    child: ListView.separated(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      padding: EdgeInsets.fromLTRB(
                                        16.w,
                                        6.h,
                                        16.w,
                                        20.h,
                                      ),
                                      itemCount: state.filteredStations.length,
                                      separatorBuilder: (_, _) =>
                                          SizedBox(height: 10.h),
                                      itemBuilder: (context, index) {
                                        final station =
                                            state.filteredStations[index];
                                        final isCurrent =
                                            audioState.currentTrack?.url ==
                                            station.url;
                                        final isPlaying =
                                            isCurrent && audioState.isPlaying;
                                        final isBuffering =
                                            isCurrent && audioState.isBuffering;
                                        final isReconnecting =
                                            isCurrent &&
                                            audioState.isReconnecting;

                                        final statusText = isReconnecting
                                            ? 'جاري إعادة الاتصال بالبث تلقائياً...'
                                            : (isPlaying
                                                  ? 'البث المباشر يعمل الآن • LIVE'
                                                  : '${station.category.arabicLabel} • بث مباشر');

                                        return Card(
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16.r,
                                            ),
                                            side: BorderSide(
                                              color: isCurrent
                                                  ? primary
                                                  : primary.withOpacity(0.14),
                                              width: isCurrent ? 1.5 : 1,
                                            ),
                                          ),
                                          child: ListTile(
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                  horizontal: 14.w,
                                                  vertical: 8.h,
                                                ),
                                            leading: Container(
                                              width: 46.w,
                                              height: 46.w,
                                              decoration: BoxDecoration(
                                                color: isCurrent
                                                    ? primary
                                                    : accent.withOpacity(0.12),
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                              ),
                                              child: Icon(
                                                _iconForCategory(
                                                  station.category,
                                                ),
                                                color: isCurrent
                                                    ? Colors.white
                                                    : accent,
                                                size: 22.sp,
                                              ),
                                            ),
                                            title: Text(
                                              station.name,
                                              style: TextStyle(
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.bold,
                                                color: isCurrent
                                                    ? accent
                                                    : null,
                                              ),
                                            ),
                                            subtitle: Text(
                                              statusText,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: isReconnecting
                                                    ? AppColorManager.duaaAccent
                                                    : (isPlaying
                                                          ? AppColorManager
                                                                .success
                                                          : Colors
                                                                .grey
                                                                .shade600),
                                              ),
                                            ),
                                            trailing: isBuffering
                                                ? SizedBox(
                                                    width: 24.w,
                                                    height: 24.w,
                                                    child:
                                                        const CircularProgressIndicator(
                                                          strokeWidth: 2.5,
                                                        ),
                                                  )
                                                : Icon(
                                                    isPlaying
                                                        ? Icons
                                                              .pause_circle_filled_rounded
                                                        : Icons
                                                              .play_circle_fill_rounded,
                                                    color: accent,
                                                    size: 36.sp,
                                                  ),
                                            onTap: () {
                                              if (isCurrent) {
                                                audioService.togglePlayPause();
                                              } else {
                                                audioService.playSingleTrack(
                                                  AudioTrack(
                                                    title: station.name,
                                                    subtitle:
                                                        '${station.category.arabicLabel} - بث مباشر',
                                                    url: station.url,
                                                    isLiveStream: true,
                                                  ),
                                                );
                                              }
                                            },
                                          ),
                                        );
                                      },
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
          );
        },
      ),
    );
  }
}

class _RadioLoadingShimmer extends StatelessWidget {
  const _RadioLoadingShimmer();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return ListView.separated(
      padding: EdgeInsets.all(16.w),
      itemCount: 7,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: primary.withOpacity(0.12)),
          ),
          child: AppShimmer(
            child: Row(
              children: [
                ShimmerBox(width: 46.w, height: 46.w, borderRadius: 12.r),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(
                        width: index.isEven ? 150.w : 120.w,
                        height: 15.h,
                        borderRadius: 6.r,
                      ),
                      SizedBox(height: 8.h),
                      ShimmerBox(width: 95.w, height: 11.h, borderRadius: 4.r),
                    ],
                  ),
                ),
                ShimmerBox(width: 34.w, height: 34.w, shape: BoxShape.circle),
              ],
            ),
          ),
        );
      },
    );
  }
}
