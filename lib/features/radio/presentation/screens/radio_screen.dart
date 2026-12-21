import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/audio_player_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/features/radio/presentation/controllers/radio_cubit.dart';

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

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final audioService = di<AudioPlayerService>();

    return BlocProvider(
      create: (_) => RadioCubit()..loadStations(),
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
                          hintText: 'ابحث عن إذاعة...',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                        onChanged: context.read<RadioCubit>().search,
                      )
                    : const Text('راديو القرآن الكريم'),
                actions: [
                  IconButton(
                    icon: Icon(_showSearch ? Icons.close : Icons.search),
                    onPressed: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          context.read<RadioCubit>().search('');
                        }
                      });
                    },
                  ),
                ],
              ),
              body: BlocBuilder<RadioCubit, RadioState>(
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
                            ElevatedButton(
                              onPressed: () => context
                                  .read<RadioCubit>()
                                  .loadStations(forceRefresh: true),
                              child: const Text('إعادة المحاولة'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (state.filteredStations.isEmpty) {
                    return const Center(child: Text('لا توجد إذاعات مطابقة'));
                  }

                  return ValueListenableBuilder<AppAudioState>(
                    valueListenable: audioService.state,
                    builder: (context, audioState, _) {
                      return ListView.separated(
                        padding: EdgeInsets.all(16.w),
                        itemCount: state.filteredStations.length,
                        separatorBuilder: (_, _) => SizedBox(height: 10.h),
                        itemBuilder: (context, index) {
                          final station = state.filteredStations[index];
                          final isCurrent =
                              audioState.currentTrack?.url == station.url;
                          final isPlaying = isCurrent && audioState.isPlaying;
                          final isBuffering =
                              isCurrent && audioState.isBuffering;

                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              side: BorderSide(
                                color: isCurrent
                                    ? primary
                                    : primary.withOpacity(0.14),
                                width: isCurrent ? 1.5 : 1,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              leading: Container(
                                width: 46.w,
                                height: 46.w,
                                decoration: BoxDecoration(
                                  color: isCurrent
                                      ? primary
                                      : primary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  Icons.radio_rounded,
                                  color: isCurrent ? Colors.white : primary,
                                  size: 24.sp,
                                ),
                              ),
                              title: Text(
                                station.name,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isCurrent ? primary : null,
                                ),
                              ),
                              subtitle: Text(
                                isPlaying
                                    ? 'البث المباشر يعمل الآن'
                                    : 'اضغط للاستماع للبث المباشر',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: isPlaying
                                      ? Colors.green
                                      : Colors.grey.shade600,
                                ),
                              ),
                              trailing: isBuffering
                                  ? SizedBox(
                                      width: 24.w,
                                      height: 24.w,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Icon(
                                      isPlaying
                                          ? Icons.pause_circle_filled_rounded
                                          : Icons.play_circle_fill_rounded,
                                      color: primary,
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
                                          'راديو القرآن الكريم - بث مباشر',
                                      url: station.url,
                                      isLiveStream: true,
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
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
