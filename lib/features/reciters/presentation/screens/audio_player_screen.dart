import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/services/audio_player_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';

class AudioPlayerScreen extends StatelessWidget {
  const AudioPlayerScreen({super.key});

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final audioService = di<AudioPlayerService>();
    final primary = Theme.of(context).primaryColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('مشغّل التلاوة')),
        body: ValueListenableBuilder<AppAudioState>(
          valueListenable: audioService.state,
          builder: (context, state, _) {
            final track = state.currentTrack;
            if (track == null) {
              return const Center(child: Text('لا يوجد ملف صوتي قيد التشغيل'));
            }

            final totalMs = state.duration.inMilliseconds.toDouble();
            final posMs = state.position.inMilliseconds.toDouble().clamp(
              0.0,
              totalMs > 0 ? totalMs : 1.0,
            );

            return SingleChildScrollView(
              padding: EdgeInsets.all(24.w),
              child: Column(
                children: [
                  SizedBox(height: 16.h),
                  Container(
                    width: 220.w,
                    height: 220.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [primary, primary.withOpacity(0.7)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(0.32),
                          blurRadius: 28.r,
                          offset: Offset(0, 12.h),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 92.sp,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    track.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.amiri(
                      fontSize: 30.sp,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    track.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  if (state.errorMessage != null) ...[
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        state.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red, fontSize: 13.sp),
                      ),
                    ),
                  ],
                  SizedBox(height: 28.h),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      children: [
                        Slider(
                          value: totalMs > 0 ? posMs : 0,
                          min: 0,
                          max: totalMs > 0 ? totalMs : 1,
                          activeColor: primary,
                          onChanged: totalMs > 0
                              ? (val) => audioService.seek(
                                  Duration(milliseconds: val.round()),
                                )
                              : null,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(state.position),
                                style: TextStyle(fontSize: 12.sp),
                              ),
                              Text(
                                _formatDuration(state.duration),
                                style: TextStyle(fontSize: 12.sp),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          tooltip: 'عشوائي',
                          icon: Icon(
                            Icons.shuffle_rounded,
                            color: state.isShuffleEnabled
                                ? primary
                                : Colors.grey,
                          ),
                          onPressed: audioService.toggleShuffle,
                        ),
                        IconButton(
                          tooltip: 'السابق',
                          iconSize: 32.sp,
                          icon: const Icon(Icons.skip_previous_rounded),
                          onPressed: state.playlist.length > 1
                              ? audioService.previous
                              : null,
                        ),
                        IconButton(
                          tooltip: 'ترجيع 10 ثواني',
                          iconSize: 28.sp,
                          icon: const Icon(Icons.replay_10_rounded),
                          onPressed: audioService.seekBackward,
                        ),
                        Container(
                          width: 68.w,
                          height: 68.w,
                          decoration: BoxDecoration(
                            color: primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primary.withOpacity(0.35),
                                blurRadius: 16.r,
                                offset: Offset(0, 6.h),
                              ),
                            ],
                          ),
                          child: state.isBuffering
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : IconButton(
                                  iconSize: 38.sp,
                                  color: Colors.white,
                                  icon: Icon(
                                    state.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                  onPressed: audioService.togglePlayPause,
                                ),
                        ),
                        IconButton(
                          tooltip: 'تقديم 10 ثواني',
                          iconSize: 28.sp,
                          icon: const Icon(Icons.forward_10_rounded),
                          onPressed: audioService.seekForward,
                        ),
                        IconButton(
                          tooltip: 'التالي',
                          iconSize: 32.sp,
                          icon: const Icon(Icons.skip_next_rounded),
                          onPressed: state.playlist.length > 1
                              ? audioService.next
                              : null,
                        ),
                        IconButton(
                          tooltip: 'تكرار السورة',
                          icon: Icon(
                            Icons.repeat_one_rounded,
                            color: state.isRepeatOne ? primary : Colors.grey,
                          ),
                          onPressed: audioService.toggleRepeat,
                        ),
                      ],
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
