import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mohtadon/core/services/daily_habits_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';
import 'package:mohtadon/features/azkar/data/services/azkar_audio_service.dart';
import 'package:mohtadon/features/azkar/presentation/widgets/azkar_islamic_background.dart';
import 'package:mohtadon/features/azkar/presentation/widgets/azkar_zekr_text.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AzkarDetailsScreen extends StatefulWidget {
  const AzkarDetailsScreen({
    required this.category,
    super.key,
    this.contextSlot,
    this.customTitle,
  });

  final AzkarCategoryModel category;
  final AzkarSlot? contextSlot;
  final String? customTitle;

  @override
  State<AzkarDetailsScreen> createState() => _AzkarDetailsScreenState();
}

class _AzkarDetailsScreenState extends State<AzkarDetailsScreen>
    with SingleTickerProviderStateMixin {
  static const String _prefFontSize = 'azkar_reader_font_size_v1';

  late List<int> _remainingCounts;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  final ScrollController _scrollController = ScrollController();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Map<String, String> _localAudioPaths = {};
  late List<GlobalKey> _cardKeys;

  int _activeIndex = 0;
  int? _playingIndex;
  int _playbackToken = 0;
  bool _isAudioPlaying = false;
  bool _allAudioDownloaded = false;
  double? _downloadProgress;
  double _fontSize = 24;
  bool _finished = false;
  bool _celebratedCompletion = false;

  bool get _hasAnyAudio => widget.category.items.any((e) => e.audioUrl != null);

  @override
  void initState() {
    super.initState();
    _remainingCounts = widget.category.items.map((e) => e.count).toList();
    _cardKeys = List<GlobalKey>.generate(
      widget.category.items.length,
      (_) => GlobalKey(),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    unawaited(_loadFontSize());
    if (_hasAnyAudio) {
      unawaited(_refreshAudioStatus());
    }
  }

  @override
  void dispose() {
    _playbackToken++;
    _pulseController.dispose();
    _scrollController.dispose();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  Future<void> _loadFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getDouble(_prefFontSize);
    if (saved != null && mounted) {
      setState(() => _fontSize = saved.clamp(18.0, 34.0));
    }
  }

  Future<void> _changeFontSize(double delta) async {
    final next = (_fontSize + delta).clamp(18.0, 34.0);
    setState(() => _fontSize = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_prefFontSize, next);
  }

  Future<void> _refreshAudioStatus() async {
    final urls = widget.category.items
        .map((e) => e.audioUrl)
        .whereType<String>()
        .toSet();
    final downloaded = await AzkarAudioService.areAllDownloaded(urls);
    if (mounted) {
      setState(() => _allAudioDownloaded = downloaded);
    }
  }

  void _scrollToIndex(int index) {
    if (index < 0 || index >= _cardKeys.length) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _cardKeys[index].currentContext;
      if (mounted && ctx != null) {
        unawaited(
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 340),
            curve: Curves.easeOutCubic,
            alignment: 0.08,
          ),
        );
      }
    });
  }

  void _stopAudio() {
    _playbackToken++;
    _isAudioPlaying = false;
    _playingIndex = null;
    unawaited(_audioPlayer.stop());
  }

  Future<String?> _getOrDownloadAudio(String url) async {
    final cached = _localAudioPaths[url];
    if (cached != null) return cached;
    try {
      final path = await AzkarAudioService.download(url);
      _localAudioPaths[url] = path;
      return path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _toggleAudioForIndex(int index) async {
    if (_finished || index < 0 || index >= widget.category.items.length) return;
    if (_isAudioPlaying && _playingIndex == index) {
      setState(_stopAudio);
      return;
    }

    setState(() => _activeIndex = index);
    _scrollToIndex(index);
    unawaited(_playAudioSequenceFrom(index));
  }

  Future<void> _playAudioSequenceFrom(int startIndex) async {
    if (_finished || !mounted) return;
    final token = ++_playbackToken;
    var index = startIndex;

    setState(() {
      _isAudioPlaying = true;
      _playingIndex = index;
    });

    try {
      while (mounted &&
          !_finished &&
          _isAudioPlaying &&
          token == _playbackToken &&
          index < widget.category.items.length) {
        final item = widget.category.items[index];
        final url = item.audioUrl;
        if (url == null) {
          if (mounted && token == _playbackToken) {
            setState(() {
              _activeIndex = index;
              _isAudioPlaying = false;
              _playingIndex = null;
            });
            _scrollToIndex(index);
          }
          return;
        }

        final path = await _getOrDownloadAudio(url);
        if (path == null) {
          if (mounted && token == _playbackToken) {
            setState(_stopAudio);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تعذر تحميل الملف الصوتي. تحقق من الإنترنت.'),
              ),
            );
          }
          return;
        }

        if (!mounted || token != _playbackToken) return;
        setState(() {
          _activeIndex = index;
          _playingIndex = index;
          _isAudioPlaying = true;
        });
        _scrollToIndex(index);

        while (mounted &&
            !_finished &&
            _isAudioPlaying &&
            token == _playbackToken &&
            _remainingCounts[index] > 0) {
          await _audioPlayer.stop();
          await _audioPlayer.setFilePath(path);
          await _audioPlayer.play();

          if (_audioPlayer.processingState != ProcessingState.completed) {
            await _audioPlayer.playerStateStream.firstWhere(
              (state) =>
                  state.processingState == ProcessingState.completed ||
                  token != _playbackToken ||
                  !_isAudioPlaying ||
                  !mounted,
            );
          }

          if (!mounted || !_isAudioPlaying || token != _playbackToken) return;
          _decrementAt(index, fromAudio: true);
        }

        if (_finished) return;
        index++;
      }
    } catch (_) {
      if (mounted && token == _playbackToken) {
        setState(_stopAudio);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تشغيل التلاوة الصوتية')),
        );
      }
    } finally {
      if (mounted && token == _playbackToken) {
        setState(() {
          _isAudioPlaying = false;
          _playingIndex = null;
        });
      }
    }
  }

  Future<void> _downloadAllAudio() async {
    if (_downloadProgress != null) return;
    final urls = widget.category.items
        .map((e) => e.audioUrl)
        .whereType<String>()
        .toSet()
        .toList();
    if (urls.isEmpty) return;

    setState(() => _downloadProgress = 0);
    try {
      for (var i = 0; i < urls.length; i++) {
        _localAudioPaths[urls[i]] = await AzkarAudioService.download(urls[i]);
        if (mounted) {
          setState(() => _downloadProgress = (i + 1) / urls.length);
        }
      }
      if (mounted) {
        setState(() => _allAudioDownloaded = true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحميل بعض الملفات الصوتية')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _downloadProgress = null);
      }
    }
  }

  void _handleTapActive() {
    if (_finished || widget.category.items.isEmpty) return;
    if (_isAudioPlaying) {
      setState(_stopAudio);
    }

    unawaited(di<DailyHabitsService>().playTapFeedback());
    unawaited(
      _pulseController.forward().then((_) => _pulseController.reverse()),
    );

    _decrementAt(_activeIndex);
  }

  void _decrementAt(int index, {bool fromAudio = false}) {
    if (index < 0 || index >= _remainingCounts.length) return;
    final current = _remainingCounts[index];
    if (current <= 0) {
      _advanceToNextPending(from: index);
      return;
    }

    setState(() {
      _remainingCounts[index] = current - 1;
    });
    _syncSlotProgress();

    if (_remainingCounts[index] == 0) {
      final allDone = _remainingCounts.every((c) => c == 0);
      if (allDone) {
        _stopAudio();
        setState(() => _finished = true);
      } else if (!fromAudio) {
        Future<void>.delayed(const Duration(milliseconds: 280), () {
          if (!mounted || _finished) return;
          _advanceToNextPending(from: index);
        });
      }
    }
  }

  void _advanceToNextPending({required int from}) {
    for (var i = from + 1; i < _remainingCounts.length; i++) {
      if (_remainingCounts[i] > 0) {
        setState(() => _activeIndex = i);
        _scrollToIndex(i);
        return;
      }
    }
    for (var i = 0; i < from; i++) {
      if (_remainingCounts[i] > 0) {
        setState(() => _activeIndex = i);
        _scrollToIndex(i);
        return;
      }
    }
  }

  void _selectIndex(int index) {
    if (index < 0 || index >= widget.category.items.length) return;
    if (_isAudioPlaying) _stopAudio();
    setState(() => _activeIndex = index);
    _scrollToIndex(index);
  }

  void _resetAll() {
    _stopAudio();
    setState(() {
      _remainingCounts = widget.category.items.map((e) => e.count).toList();
      _activeIndex = 0;
      _finished = false;
      _celebratedCompletion = false;
    });
    _scrollToIndex(0);
    _syncSlotProgress();
  }

  void _syncSlotProgress() {
    final slot = widget.contextSlot;
    if (slot == null || widget.category.items.isEmpty) return;

    final completedCount = _remainingCounts.where((c) => c == 0).length;
    final progress = completedCount / widget.category.items.length;
    final isDone = completedCount == widget.category.items.length;

    unawaited(
      di<DailyHabitsService>().updateAzkarSlotProgress(
        slot: slot,
        progress: progress,
        isDone: isDone,
      ),
    );

    if (isDone && !_celebratedCompletion && mounted) {
      _celebratedCompletion = true;
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColorManager.success,
          content: Text(
            'ما شاء الله! أتممت ${widget.customTitle ?? widget.category.category} — تم تهدئة تذكير اليوم تلقائياً',
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  IconData _feedbackIcon(TapFeedbackMode mode) {
    return switch (mode) {
      TapFeedbackMode.haptic => Icons.vibration_rounded,
      TapFeedbackMode.sound => Icons.volume_up_rounded,
      TapFeedbackMode.both => Icons.notifications_active_rounded,
      TapFeedbackMode.silent => Icons.volume_off_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final items = widget.category.items;
    final total = items.length;
    final completedCount = _remainingCounts.where((c) => c == 0).length;
    final safeActiveIndex = total == 0 ? 0 : _activeIndex.clamp(0, total - 1);
    final activeItem = total == 0 ? null : items[safeActiveIndex];
    final activeRemaining = total == 0 ? 0 : _remainingCounts[safeActiveIndex];
    final habits = di<DailyHabitsService>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.customTitle ?? widget.category.category),
          actions: [
            IconButton(
              tooltip: 'تصغير الخط',
              icon: const Icon(Icons.text_decrease_rounded),
              onPressed: () => _changeFontSize(-2),
            ),
            IconButton(
              tooltip: 'تكبير الخط',
              icon: const Icon(Icons.text_increase_rounded),
              onPressed: () => _changeFontSize(2),
            ),
            ValueListenableBuilder<DailyHabitsState>(
              valueListenable: habits.state,
              builder: (context, habitsState, _) {
                final label = DailyHabitsService.feedbackModeLabel(
                  habitsState.feedbackMode,
                );
                return IconButton(
                  tooltip: 'نمط العداد: $label',
                  icon: Icon(_feedbackIcon(habitsState.feedbackMode)),
                  onPressed: () async {
                    await habits.cycleFeedbackMode();
                    if (!context.mounted) return;
                    final nextLabel = DailyHabitsService.feedbackModeLabel(
                      habits.state.value.feedbackMode,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('نمط العدّاد: $nextLabel'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                );
              },
            ),
            IconButton(
              tooltip: 'إعادة العداد',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _resetAll,
            ),
          ],
        ),
        body: AzkarIslamicBackground(
          child: _finished
              ? _buildCompletionState(context, primary)
              : Column(
                  children: [
                    // Top Progress & Offline Audio Bar (Azkary style)
                    Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 8.h),
                      child: Row(
                        children: [
                          Text(
                            'الذكر ${safeActiveIndex + 1} من $total',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColorManager.darkText
                                  : AppColorManager.deepTealText,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8.r),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : completedCount / total,
                                minHeight: 8.h,
                                backgroundColor: primary.withOpacity(0.18),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  primary,
                                ),
                              ),
                            ),
                          ),
                          if (_hasAnyAudio) ...[
                            SizedBox(width: 6.w),
                            _downloadProgress == null
                                ? IconButton(
                                    tooltip: _allAudioDownloaded
                                        ? 'تم تحميل كل الأصوات'
                                        : 'تحميل كل الأصوات للاستماع أوفلاين',
                                    onPressed: _allAudioDownloaded
                                        ? null
                                        : _downloadAllAudio,
                                    icon: Icon(
                                      _allAudioDownloaded
                                          ? Icons.check_circle_rounded
                                          : Icons.download_rounded,
                                      color: _allAudioDownloaded
                                          ? AppColorManager.success
                                          : primary,
                                    ),
                                  )
                                : SizedBox(
                                    width: 30.w,
                                    height: 30.w,
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: CircularProgressIndicator(
                                        value: _downloadProgress,
                                        strokeWidth: 3,
                                      ),
                                    ),
                                  ),
                          ],
                        ],
                      ),
                    ),

                    // Vertical Focus Slider (active card sharp, inactive cards softly blurred)
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: Column(
                          children: [
                            for (var i = 0; i < total; i++)
                              _buildFocusCard(
                                context,
                                item: items[i],
                                index: i,
                                remaining: _remainingCounts[i],
                                isActive: i == safeActiveIndex,
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Fixed Bottom Thumb-Accessible Tasbeeh Action Panel
                    if (activeItem != null)
                      _buildBottomTasbeehPanel(
                        context,
                        primary: primary,
                        isDark: isDark,
                        activeItem: activeItem,
                        remaining: activeRemaining,
                        activeIndex: safeActiveIndex,
                        total: total,
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildFocusCard(
    BuildContext context, {
    required ZekrItemModel item,
    required int index,
    required int remaining,
    required bool isActive,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final accent = isDark
        ? AppColorManager.primaryLight
        : AppColorManager.primary;
    final isDone = remaining == 0;
    final maxHeight =
        MediaQuery.sizeOf(context).height * (isActive ? 0.58 : 0.2);

    final cardBody = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isDone
              ? (isDark
                    ? AppColorManager.success.withOpacity(0.14)
                    : const Color(0xFFEDF8F2))
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(isDark ? 0.16 : 0.09),
              blurRadius: isActive ? 14.r : 8.r,
              offset: Offset(0, 4.h),
            ),
          ],
          border: Border.all(
            color: isDone
                ? AppColorManager.success.withOpacity(0.55)
                : (item.isQuran
                      ? AppColorManager.primaryLight.withOpacity(0.65)
                      : primary.withOpacity(isActive ? 0.28 : 0.12)),
            width: item.isQuran || isDone ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: isActive ? _handleTapActive : () => _selectIndex(index),
          borderRadius: BorderRadius.circular(20.r),
          child: SingleChildScrollView(
            physics: isActive
                ? const BouncingScrollPhysics()
                : const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 18.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top Row: Audio button + Quran/Ornament badge + Copy/Share
                Row(
                  children: [
                    if (item.audioUrl != null)
                      IconButton.filledTonal(
                        tooltip: _isAudioPlaying && _playingIndex == index
                            ? 'إيقاف التلاوة'
                            : 'استماع للذكر',
                        onPressed: () => _toggleAudioForIndex(index),
                        icon: Icon(
                          _isAudioPlaying && _playingIndex == index
                              ? Icons.pause_rounded
                              : Icons.volume_up_rounded,
                        ),
                      )
                    else
                      SizedBox(width: 40.w),
                    Expanded(
                      child: Center(
                        child: item.isQuran
                            ? Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: accent.withOpacity(0.32),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.menu_book_rounded,
                                      color: accent,
                                      size: 15.sp,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      item.surah ?? 'آية قرآنية',
                                      style: TextStyle(
                                        color: accent,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Icon(
                                isDone
                                    ? Icons.check_circle_rounded
                                    : Icons.auto_awesome,
                                color: isDone
                                    ? AppColorManager.success
                                    : accent,
                                size: 22.sp,
                              ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'نسخ',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 18.sp,
                            color: Colors.grey.shade600,
                          ),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: item.text),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم نسخ الذكر'),
                                duration: Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'مشاركة',
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.share_rounded,
                            size: 18.sp,
                            color: Colors.grey.shade600,
                          ),
                          onPressed: () async {
                            await SharePlus.instance.share(
                              ShareParams(text: item.text),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 8.h),

                // Main Zekr Text with Quranic Verse Seal support
                AzkarZekrText(
                  text: item.text,
                  fontSize: _fontSize,
                  isQuran: item.isQuran,
                ),

                // Virtue / Bless Box (فضل الذكر)
                if (item.bless.isNotEmpty) ...[
                  SizedBox(height: 14.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(isDark ? 0.14 : 0.06),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: primary.withOpacity(0.12)),
                    ),
                    child: Text(
                      item.bless,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark
                            ? Colors.white70
                            : AppColorManager.subtitleTealText,
                        fontSize: 13.sp,
                        height: 1.5,
                      ),
                    ),
                  ),
                ] else ...[
                  SizedBox(height: 10.h),
                  Text(
                    'المصدر: حصن المسلم — من أذكار الكتاب والسنة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: isDark ? Colors.white54 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return Padding(
      key: _cardKeys[index],
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: isActive
          ? cardBody
          : GestureDetector(
              onTap: () => _selectIndex(index),
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 2.6, sigmaY: 2.6),
                child: Opacity(opacity: 0.54, child: cardBody),
              ),
            ),
    );
  }

  Widget _buildBottomTasbeehPanel(
    BuildContext context, {
    required Color primary,
    required bool isDark,
    required ZekrItemModel activeItem,
    required int remaining,
    required int activeIndex,
    required int total,
  }) {
    final progressValue = activeItem.count == 0
        ? 1.0
        : (remaining / activeItem.count).clamp(0.0, 1.0);
    final accent = isDark
        ? AppColorManager.primaryLight
        : AppColorManager.primary;

    return Material(
      elevation: 12,
      color: Theme.of(context).cardColor,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          border: Border(top: BorderSide(color: primary.withOpacity(0.22))),
        ),
        child: InkWell(
          onTap: _handleTapActive,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              child: Row(
                children: [
                  // Previous / Next subtle controls
                  IconButton(
                    tooltip: 'الذكر السابق',
                    onPressed: activeIndex > 0
                        ? () => _selectIndex(activeIndex - 1)
                        : null,
                    icon: const Icon(Icons.keyboard_arrow_up_rounded),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    tooltip: 'الذكر التالي',
                    onPressed: activeIndex < total - 1
                        ? () => _selectIndex(activeIndex + 1)
                        : null,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    visualDensity: VisualDensity.compact,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.touch_app_rounded,
                            color: accent,
                            size: 19.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'اضغط للتسبيح',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColorManager.darkText
                                      : AppColorManager.deepTealText,
                                ),
                              ),
                              Text(
                                'المس هنا أو على الكارت للعد',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Animated Ring Counter Button
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 66.w,
                          height: 66.w,
                          child: CircularProgressIndicator(
                            value: progressValue,
                            strokeWidth: 5,
                            backgroundColor: primary.withOpacity(0.16),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColorManager.primaryLight,
                            ),
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Container(
                          width: 54.w,
                          height: 54.w,
                          decoration: BoxDecoration(
                            color: remaining == 0
                                ? AppColorManager.success
                                : primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: primary.withOpacity(0.32),
                                blurRadius: 10.r,
                                offset: Offset(0, 4.h),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$remaining',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19.sp,
                                  fontWeight: FontWeight.bold,
                                  height: 1.05,
                                ),
                              ),
                              Text(
                                'من ${activeItem.count}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 10.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionState(BuildContext context, Color primary) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Container(
          padding: EdgeInsets.all(26.w),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: primary.withOpacity(0.32), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.12),
                blurRadius: 20.r,
                offset: Offset(0, 8.h),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72.w,
                height: 72.w,
                decoration: BoxDecoration(
                  color: AppColorManager.success.withOpacity(0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: AppColorManager.success,
                  size: 46.sp,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'تم الانتهاء من الأذكار بحمد الله',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8.h),
              Text(
                'تقبّل الله منك وجعلها نورًا وسكينة في يومك.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _resetAll,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('إعادة القراءة'),
                  ),
                  SizedBox(width: 12.w),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.done_rounded),
                    label: const Text('العودة'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
