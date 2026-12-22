import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/services/audio_player_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';

class MiniAudioPlayer extends StatelessWidget {
  const MiniAudioPlayer({
    super.key,
    this.onTapPlayer,
    this.extraBottomMargin = 0,
  });

  final VoidCallback? onTapPlayer;
  final double extraBottomMargin;

  @override
  Widget build(BuildContext context) {
    final audioService = di<AudioPlayerService>();
    return ValueListenableBuilder<AppAudioState>(
      valueListenable: audioService.state,
      builder: (context, audioState, _) {
        final track = audioState.currentTrack;
        if (track == null) return const SizedBox.shrink();

        final primary = Theme.of(context).primaryColor;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: track.isLiveStream ? null : onTapPlayer,
            child: Container(
              margin: EdgeInsets.fromLTRB(
                12.w,
                6.h,
                12.w,
                6.h + extraBottomMargin,
              ),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.3),
                    blurRadius: 12.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      track.isLiveStream
                          ? Icons.radio_rounded
                          : Icons.graphic_eq_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (track.subtitle.isNotEmpty)
                          Text(
                            track.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (audioState.isBuffering)
                    SizedBox(
                      width: 22.w,
                      height: 22.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else
                    IconButton(
                      onPressed: audioService.togglePlayPause,
                      icon: Icon(
                        audioState.isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 32.sp,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  SizedBox(width: 8.w),
                  IconButton(
                    onPressed: audioService.stop,
                    icon: Icon(
                      Icons.close_rounded,
                      color: Colors.white.withOpacity(0.9),
                      size: 20.sp,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
