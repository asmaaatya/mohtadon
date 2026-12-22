import 'dart:async';
import 'dart:io';

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mohtadon/core/services/kids_corner_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/kids_corner/data/kids_content_data.dart';
import 'package:mohtadon/features/kids_corner/data/models/kids_models.dart';
import 'package:mohtadon/features/kids_corner/presentation/widgets/kids_celebration_widget.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class KidsAzkarScreen extends StatelessWidget {
  const KidsAzkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = di<KidsCornerService>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4FAFB),
        appBar: AppBar(title: const Text('أذكاري في كل موقف')),
        body: ValueListenableBuilder<KidsCornerState>(
          valueListenable: service.state,
          builder: (context, state, _) {
            return ListView.separated(
              padding: EdgeInsets.all(18.w),
              itemCount: KidsContentData.situationalAzkar.length,
              separatorBuilder: (_, _) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final item = KidsContentData.situationalAzkar[index];
                final doneToday = state.todayCompletedAzkar.contains(item.id);
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => KidsZekrPracticeScreen(item: item),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: doneToday
                            ? AppColorManager.success
                            : item.accentColor.withOpacity(0.3),
                        width: doneToday ? 2 : 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: item.accentColor.withOpacity(0.08),
                          blurRadius: 12.r,
                          offset: Offset(0, 4.h),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 58.w,
                          height: 58.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: item.accentColor.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Text(
                            item.emoji,
                            style: TextStyle(fontSize: 30.sp),
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.situationTitle,
                                style: TextStyle(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColorManager.deepTealText,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                item.situationSubtitle,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: doneToday
                                ? AppColorManager.success
                                : item.accentColor.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            doneToday
                                ? Icons.star_rounded
                                : Icons.mic_none_rounded,
                            color: doneToday ? Colors.white : item.accentColor,
                            size: 22.sp,
                          ),
                        ),
                      ],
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

class KidsZekrPracticeScreen extends StatefulWidget {
  const KidsZekrPracticeScreen({super.key, required this.item});

  final KidsZekrItem item;

  @override
  State<KidsZekrPracticeScreen> createState() => _KidsZekrPracticeScreenState();
}

class _KidsZekrPracticeScreenState extends State<KidsZekrPracticeScreen> {
  static const int _maxRecordSeconds = 8;

  final FlutterTts _tts = FlutterTts();
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _replayPlayer = AudioPlayer();
  final TextEditingController _goodThingController = TextEditingController();

  bool _isListeningModel = false;
  bool _isRecording = false;
  bool _isReplaying = false;
  bool _showPraise = false;
  int _recordSecondsLeft = _maxRecordSeconds;
  String? _recordedFilePath;
  Timer? _recordTimer;
  StreamSubscription<PlayerState>? _playerSub;

  @override
  void initState() {
    super.initState();
    _goodThingController.text =
        di<KidsCornerService>().state.value.goodThingToday;
    unawaited(_setupTts());
    _playerSub = _replayPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      final playing =
          state.playing && state.processingState != ProcessingState.completed;
      setState(() => _isReplaying = playing);
    });
  }

  Future<void> _setupTts() async {
    try {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.1);
      _tts.setCompletionHandler(() {
        if (mounted) setState(() => _isListeningModel = false);
      });
    } catch (_) {
      // TTS unavailable on test/unsupported platform
    }
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    unawaited(_playerSub?.cancel());
    unawaited(_tts.stop());
    unawaited(_recorder.dispose());
    unawaited(_replayPlayer.dispose());
    _goodThingController.dispose();
    super.dispose();
  }

  Future<void> _listenFirst() async {
    if (_isRecording) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _isListeningModel = true);
    try {
      await _tts.stop();
      await _tts.speak(widget.item.zekrText);
    } catch (_) {
      if (mounted) setState(() => _isListeningModel = false);
    }
  }

  Future<void> _toggleRecord() async {
    if (_isRecording) {
      await _stopRecordingAndCelebrate();
      return;
    }

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'نحتاج إذن الميكروفون ليسجّل البطل صوته (يُحفظ على الجهاز فقط).',
            ),
          ),
        );
        return;
      }

      await _tts.stop();
      await _replayPlayer.stop();

      final tempDir = await getTemporaryDirectory();
      final outPath = p.join(tempDir.path, 'kids_zekr_${widget.item.id}.m4a');
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000),
        path: outPath,
      );

      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      setState(() {
        _isRecording = true;
        _showPraise = false;
        _recordSecondsLeft = _maxRecordSeconds;
      });

      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_recordSecondsLeft <= 1) {
          timer.cancel();
          unawaited(_stopRecordingAndCelebrate());
        } else {
          setState(() => _recordSecondsLeft--);
        }
      });
    } catch (_) {
      // Fallback: still reward the child gently even if mic is unavailable on emulator
      await _celebrateWithoutRecording();
    }
  }

  Future<void> _stopRecordingAndCelebrate() async {
    _recordTimer?.cancel();
    String? path;
    try {
      path = await _recorder.stop();
    } catch (_) {
      path = null;
    }
    await di<KidsCornerService>().completeZekr(
      zekrId: widget.item.id,
      situationTitle: widget.item.situationTitle,
    );
    if (!mounted) return;
    unawaited(HapticFeedback.heavyImpact());
    setState(() {
      _isRecording = false;
      _recordedFilePath = path;
      _showPraise = true;
    });
  }

  Future<void> _celebrateWithoutRecording() async {
    await di<KidsCornerService>().completeZekr(
      zekrId: widget.item.id,
      situationTitle: widget.item.situationTitle,
    );
    if (!mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _isRecording = false;
      _showPraise = true;
    });
  }

  Future<void> _replayOwnVoice() async {
    final path = _recordedFilePath;
    if (path == null || !await File(path).exists()) return;
    try {
      await _replayPlayer.setFilePath(path);
      await _replayPlayer.play();
    } catch (_) {
      // Ignore playback error
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.item.accentColor;
    final childName = di<KidsCornerService>().state.value.childName;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4FAFB),
        appBar: AppBar(
          backgroundColor: accent,
          title: Text(widget.item.situationTitle),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Situation & Zekr Card
              Container(
                padding: EdgeInsets.all(22.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: accent.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.1),
                      blurRadius: 16.r,
                      offset: Offset(0, 6.h),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(widget.item.emoji, style: TextStyle(fontSize: 52.sp)),
                    SizedBox(height: 12.h),
                    Text(
                      widget.item.zekrText,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.amiri(
                        fontSize: 30.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColorManager.deepTealText,
                        height: 1.8,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        widget.item.simpleMeaning,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColorManager.deepTealText,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18.h),

              // Step 1: Listen First
              SizedBox(
                height: 54.h,
                child: OutlinedButton.icon(
                  onPressed: _listenFirst,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: accent, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  icon: Icon(
                    _isListeningModel
                        ? Icons.graphic_eq_rounded
                        : Icons.volume_up_rounded,
                    size: 26.sp,
                  ),
                  label: Text(
                    _isListeningModel
                        ? 'جاري النطق...'
                        : '1. اسمع الذكر أولاً 🔊',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 18.h),

              // Step 2: Big 1-Tap Mic Button
              Center(
                child: Column(
                  children: [
                    Text(
                      _isRecording
                          ? 'تكلّم الآن يا بطل... ($_recordSecondsLeft ث)'
                          : '2. اضغط وسجّل صوتك الجميل 🎤',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: _isRecording
                            ? Colors.redAccent
                            : AppColorManager.deepTealText,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    GestureDetector(
                      onTap: _toggleRecord,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: _isRecording ? 116.w : 104.w,
                        height: _isRecording ? 116.w : 104.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isRecording ? Colors.redAccent : accent,
                          boxShadow: [
                            BoxShadow(
                              color: (_isRecording ? Colors.redAccent : accent)
                                  .withOpacity(0.38),
                              blurRadius: _isRecording ? 26.r : 16.r,
                              spreadRadius: _isRecording ? 4 : 0,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                          color: Colors.white,
                          size: 48.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'صوتك يُحفظ على جهازك فقط ولا يُرسل لأي مكان 🔒',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 18.h),

              // Step 3: Warm Zero-Judgment Praise + Replay Own Voice
              if (_showPraise)
                ZoomIn(
                  duration: const Duration(milliseconds: 450),
                  child: Container(
                    padding: EdgeInsets.all(18.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: Colors.amber.shade400,
                        width: 1.8,
                      ),
                    ),
                    child: Column(
                      children: [
                        KidsCelebrationLottie(
                          style: KidsCelebrationStyle.starBurst,
                          size: 112.w,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'برافو يا $childName! صوتك جميل جداً!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColorManager.deepTealText,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'حصلت على نجمة جديدة في ألبومك ⭐',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.amber.shade900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_recordedFilePath != null) ...[
                          SizedBox(height: 12.h),
                          ElevatedButton.icon(
                            onPressed: _replayOwnVoice,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                            ),
                            icon: Icon(
                              _isReplaying
                                  ? Icons.graphic_eq_rounded
                                  : Icons.play_circle_fill_rounded,
                            ),
                            label: Text(
                              _isReplaying
                                  ? 'أنت تسمع صوتك الآن...'
                                  : 'اسمع صوتك الحلو 🔊',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              else
                Center(
                  child: TextButton.icon(
                    onPressed: _celebrateWithoutRecording,
                    icon: const Icon(Icons.star_outline_rounded),
                    label: const Text('قرأته بنفسي بدون تسجيل ✓'),
                  ),
                ),

              // Bedtime Gentle Reflection Question
              if (widget.item.askGoodThingToday) ...[
                SizedBox(height: 20.h),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18.r),
                    border: Border.all(color: accent.withOpacity(0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '🌟 سؤال قبل النوم: إيه أحسن حاجة حصلت النهاردة؟',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      TextField(
                        controller: _goodThingController,
                        decoration: InputDecoration(
                          hintText: 'مثلاً: لعبت مع أصحابي، أكلت أكلة بحبها...',
                          hintStyle: TextStyle(color: Colors.grey.shade500),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ElevatedButton(
                        onPressed: () async {
                          await di<KidsCornerService>().saveGoodThingToday(
                            _goodThingController.text,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppColorManager.success,
                              content: Text(
                                'الحمد لله! نوم هادئ وأحلام سعيدة 🌙',
                              ),
                            ),
                          );
                        },
                        child: const Text('احفظ لحظتي الجميلة 💛'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
