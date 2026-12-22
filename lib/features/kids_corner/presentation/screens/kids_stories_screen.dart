import 'dart:async';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/kids_corner/data/kids_content_data.dart';
import 'package:mohtadon/features/kids_corner/data/models/kids_models.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_celebration_widget.dart';

class KidsStoriesScreen extends StatelessWidget {
  const KidsStoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = di<KidsCornerService>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(title: const Text('قصصي الحلوة 📖')),
        body: ValueListenableBuilder<KidsCornerState>(
          valueListenable: service.state,
          builder: (context, state, _) {
            return ListView.separated(
              padding: EdgeInsets.all(18.w),
              itemCount: KidsContentData.stories.length,
              separatorBuilder: (_, _) => SizedBox(height: 14.h),
              itemBuilder: (context, index) {
                final story = KidsContentData.stories[index];
                final unlocked =
                    state.activeDaysCount >= story.requiredActiveDays;
                final completed = state.completedStoryIds.contains(story.id);
                final remainingDays =
                    (story.requiredActiveDays - state.activeDaysCount).clamp(
                      0,
                      99,
                    );

                return InkWell(
                  onTap: unlocked
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  KidsStoryReaderScreen(story: story),
                            ),
                          );
                        }
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'تفتح هذه القصة الجميلة بعد $remainingDays يوم إنجاز في ركن الأطفال ⭐',
                              ),
                            ),
                          );
                        },
                  borderRadius: BorderRadius.circular(20.r),
                  child: Opacity(
                    opacity: unlocked ? 1.0 : 0.65,
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: completed
                              ? AppColorManager.success
                              : story.accentColor.withOpacity(0.32),
                          width: completed ? 2 : 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60.w,
                            height: 60.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: story.accentColor.withOpacity(0.14),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Text(
                              unlocked ? story.emoji : '🔒',
                              style: TextStyle(fontSize: 30.sp),
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  story.category,
                                  style: TextStyle(
                                    fontSize: 11.sp,
                                    color: story.accentColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  story.title,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColorManager.deepTealText,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  unlocked
                                      ? story.moral
                                      : 'تفتح بعد إنجاز ${story.requiredActiveDays} أيام (متبقي $remainingDays)',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            completed
                                ? Icons.check_circle_rounded
                                : (unlocked
                                      ? Icons.play_circle_fill_rounded
                                      : Icons.lock_outline_rounded),
                            color: completed
                                ? AppColorManager.success
                                : story.accentColor,
                            size: 28.sp,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class KidsStoryReaderScreen extends StatefulWidget {
  const KidsStoryReaderScreen({super.key, required this.story});

  final KidsStoryItem story;

  @override
  State<KidsStoryReaderScreen> createState() => _KidsStoryReaderScreenState();
}

class _KidsStoryReaderScreenState extends State<KidsStoryReaderScreen> {
  final FlutterTts _tts = FlutterTts();
  int _sceneIndex = 0;
  bool _isSpeaking = false;
  int? _selectedChoiceIndex;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initTts());
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.08);
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _isSpeaking = false);
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    super.dispose();
  }

  Future<void> _toggleSpeak(String text) async {
    if (_isSpeaking) {
      await _tts.stop();
      if (mounted) setState(() => _isSpeaking = false);
      return;
    }
    setState(() => _isSpeaking = true);
    try {
      await _tts.speak(text);
    } catch (_) {
      if (mounted) setState(() => _isSpeaking = false);
    }
  }

  Future<void> _nextScene() async {
    await _tts.stop();
    if (_sceneIndex < widget.story.scenes.length - 1) {
      setState(() {
        _sceneIndex++;
        _isSpeaking = false;
        _selectedChoiceIndex = null;
      });
    } else {
      await di<KidsCornerService>().completeStory(
        storyId: widget.story.id,
        storyTitle: widget.story.title,
      );
      unawaited(HapticFeedback.mediumImpact());
      if (mounted) {
        setState(() {
          _finished = true;
          _isSpeaking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.story.accentColor;
    final scene = widget.story.scenes[_sceneIndex];
    final isLast = _sceneIndex == widget.story.scenes.length - 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3FAFB),
        appBar: AppBar(
          backgroundColor: accent,
          title: Text(widget.story.title),
        ),
        body: _finished
            ? Center(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: ZoomIn(
                    child: Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(
                          color: Colors.amber.shade400,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          KidsCelebrationLottie(
                            style: KidsCelebrationStyle.trophy,
                            size: 150.w,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'أحسنت يا بطل! أنهيت القصة!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColorManager.deepTealText,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            widget.story.moral,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15.sp,
                              color: accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 18.h),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            icon: const Icon(Icons.star_rounded),
                            label: const Text('العودة للقصص ⭐'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Progress dots
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(widget.story.scenes.length, (i) {
                        final active = i <= _sceneIndex;
                        return Container(
                          width: i == _sceneIndex ? 28.w : 10.w,
                          height: 8.h,
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          decoration: BoxDecoration(
                            color: active ? accent : accent.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 18.h),

                    // Scene Card
                    Container(
                      padding: EdgeInsets.all(22.w),
                      decoration: BoxDecoration(
                        color: scene.bgColor,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(
                          color: accent.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(scene.emoji, style: TextStyle(fontSize: 64.sp)),
                          SizedBox(height: 10.h),
                          Text(
                            scene.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                          SizedBox(height: 14.h),
                          Text(
                            scene.text,
                            textAlign: TextAlign.justify,
                            style: GoogleFonts.amiri(
                              fontSize: 22.sp,
                              height: 1.9,
                              color: AppColorManager.deepTealText,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          OutlinedButton.icon(
                            onPressed: () => _toggleSpeak(scene.text),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: accent,
                              backgroundColor: Colors.white,
                              side: BorderSide(color: accent),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            icon: Icon(
                              _isSpeaking
                                  ? Icons.stop_circle_outlined
                                  : Icons.volume_up_rounded,
                            ),
                            label: Text(
                              _isSpeaking ? 'إيقاف الصوت' : 'اسمع القصة 🔊',
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Interactive Mid-Story Question
                    if (scene.question != null && scene.choices.isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: Colors.amber.shade400),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '🤔 ${scene.question!}',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColorManager.deepTealText,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            ...List.generate(scene.choices.length, (i) {
                              final choice = scene.choices[i];
                              final selected = _selectedChoiceIndex == i;
                              return Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: InkWell(
                                  onTap: () {
                                    unawaited(HapticFeedback.lightImpact());
                                    setState(() => _selectedChoiceIndex = i);
                                  },
                                  borderRadius: BorderRadius.circular(14.r),
                                  child: Container(
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColorManager.success.withOpacity(
                                              0.14,
                                            )
                                          : const Color(0xFFF7FAFB),
                                      borderRadius: BorderRadius.circular(14.r),
                                      border: Border.all(
                                        color: selected
                                            ? AppColorManager.success
                                            : Colors.grey.shade300,
                                        width: selected ? 1.8 : 1,
                                      ),
                                    ),
                                    child: Text(
                                      choice.label,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppColorManager.deepTealText,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            if (_selectedChoiceIndex != null)
                              Container(
                                padding: EdgeInsets.all(12.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF8E1),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  scene.choices[_selectedChoiceIndex!].feedback,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppColorManager.deepTealText,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 20.h),

                    // Next / Finish Button
                    SizedBox(
                      height: 52.h,
                      child: ElevatedButton.icon(
                        onPressed: _nextScene,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        icon: Icon(
                          isLast
                              ? Icons.star_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                        label: Text(
                          isLast
                              ? 'أنهيت القصة! خُذ نجمتين ⭐'
                              : 'المشهد التالي',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
