import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/audio_player_service.dart';
import 'package:mohtadon/core/services/offline_audio_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
import 'package:mohtadon/core/theme/app_color_manager.dart';
import 'package:mohtadon/features/reciters/data/models/reciter_models.dart';
import 'package:mohtadon/features/reciters/presentation/screens/audio_player_screen.dart';

class ReciterSurahsScreen extends StatefulWidget {
  const ReciterSurahsScreen({super.key, required this.moshaf});

  final MoshafModel moshaf;

  @override
  State<ReciterSurahsScreen> createState() => _ReciterSurahsScreenState();
}

class _ReciterSurahsScreenState extends State<ReciterSurahsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final List<SurahMetaInfo> _allSurahs;
  late List<SurahMetaInfo> _filteredSurahs;
  bool _showSearch = false;
  bool _onlyOffline = false;

  @override
  void initState() {
    super.initState();
    _allSurahs = widget.moshaf.surahs;
    _filteredSurahs = _allSurahs;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters(String query) {
    final trimmed = query.trim();
    final offlineService = di<OfflineAudioService>();
    setState(() {
      _filteredSurahs = _allSurahs.where((s) {
        final matchesOffline =
            !_onlyOffline ||
            offlineService.isDownloaded(widget.moshaf.id, s.paddedId);
        final matchesQuery =
            trimmed.isEmpty ||
            s.name.contains(trimmed) ||
            s.number.toString() == trimmed;
        return matchesOffline && matchesQuery;
      }).toList();
    });
  }

  Future<void> _playSurah(SurahMetaInfo surah) async {
    final offlineService = di<OfflineAudioService>();
    final tracks = <AudioTrack>[];
    for (final s in _allSurahs) {
      final localPath = await offlineService.getLocalFilePath(
        widget.moshaf.id,
        s.paddedId,
      );
      tracks.add(
        AudioTrack(
          title: 'سورة ${s.name}',
          subtitle: '${widget.moshaf.reciterName} • ${widget.moshaf.name}',
          url: widget.moshaf.buildSurahAudioUrl(s.paddedId),
          localPath: localPath,
        ),
      );
    }

    final initialIndex = _allSurahs.indexWhere((s) => s.number == surah.number);
    unawaited(
      di<AudioPlayerService>().playPlaylist(
        tracks,
        initialIndex: initialIndex < 0 ? 0 : initialIndex,
      ),
    );
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AudioPlayerScreen()));
  }

  Future<void> _downloadSurah(SurahMetaInfo surah) async {
    final ok = await di<OfflineAudioService>().downloadSurah(
      moshafId: widget.moshaf.id,
      paddedSurahId: surah.paddedId,
      url: widget.moshaf.buildSurahAudioUrl(surah.paddedId),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ok ? AppColorManager.success : AppColorManager.error,
        content: Text(
          ok
              ? 'تم حفظ سورة ${surah.name} للاستماع بدون إنترنت ✓'
              : 'تعذر تحميل سورة ${surah.name}. تحقق من الاتصال بالإنترنت.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmDeleteOffline(SurahMetaInfo surah) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('حذف سورة ${surah.name} المحفوظة؟'),
          content: const Text(
            'سيتم إزالة الملف الصوتي من الجهاز لتوفير المساحة (يمكنك إعادة تحميله لاحقاً).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
    if (confirm == true) {
      await di<OfflineAudioService>().deleteSurah(
        moshafId: widget.moshaf.id,
        paddedSurahId: surah.paddedId,
      );
      if (mounted) _applyFilters(_searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final audioService = di<AudioPlayerService>();
    final offlineService = di<OfflineAudioService>();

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
                    hintText: 'ابحث عن سورة...',
                    hintStyle: TextStyle(color: Colors.white70),
                    border: InputBorder.none,
                  ),
                  onChanged: _applyFilters,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.moshaf.reciterName,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(widget.moshaf.name, style: TextStyle(fontSize: 11.sp)),
                  ],
                ),
          actions: [
            IconButton(
              icon: Icon(_showSearch ? Icons.close : Icons.search),
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchController.clear();
                    _applyFilters('');
                  }
                });
              },
            ),
          ],
        ),
        body: ValueListenableBuilder<Set<String>>(
          valueListenable: offlineService.downloadedKeys,
          builder: (context, downloadedSet, _) {
            final offlineCount = _allSurahs
                .where(
                  (s) => downloadedSet.contains(
                    OfflineAudioService.trackKey(widget.moshaf.id, s.paddedId),
                  ),
                )
                .length;

            final visibleSurahs = _filteredSurahs.where((s) {
              if (!_onlyOffline) return true;
              return downloadedSet.contains(
                OfflineAudioService.trackKey(widget.moshaf.id, s.paddedId),
              );
            }).toList();

            return Column(
              children: [
                // Filter bar: All Surahs vs Offline Saved Surahs
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('الكل (${_allSurahs.length})'),
                        selected: !_onlyOffline,
                        selectedColor: primary,
                        labelStyle: TextStyle(
                          color: !_onlyOffline ? Colors.white : null,
                        ),
                        onSelected: (_) {
                          _onlyOffline = false;
                          _applyFilters(_searchController.text);
                        },
                      ),
                      SizedBox(width: 8.w),
                      ChoiceChip(
                        avatar: Icon(
                          Icons.offline_pin_rounded,
                          size: 16.sp,
                          color: _onlyOffline
                              ? Colors.white
                              : AppColorManager.success,
                        ),
                        label: Text('المحفوظة أوفلاين ($offlineCount)'),
                        selected: _onlyOffline,
                        selectedColor: AppColorManager.success,
                        labelStyle: TextStyle(
                          color: _onlyOffline ? Colors.white : null,
                        ),
                        onSelected: (_) {
                          _onlyOffline = true;
                          _applyFilters(_searchController.text);
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: visibleSurahs.isEmpty
                      ? Center(
                          child: Text(
                            _onlyOffline
                                ? 'لا توجد سور محمّلة أوفلاين لهذا القارئ بعد'
                                : 'لا توجد سور مطابقة',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        )
                      : ValueListenableBuilder<Map<String, double>>(
                          valueListenable: offlineService.downloadProgress,
                          builder: (context, progressMap, _) {
                            return ValueListenableBuilder<AppAudioState>(
                              valueListenable: audioService.state,
                              builder: (context, audioState, _) {
                                return ListView.separated(
                                  padding: EdgeInsets.all(16.w),
                                  itemCount: visibleSurahs.length,
                                  separatorBuilder: (_, _) =>
                                      SizedBox(height: 10.h),
                                  itemBuilder: (context, index) {
                                    final surah = visibleSurahs[index];
                                    final url = widget.moshaf
                                        .buildSurahAudioUrl(surah.paddedId);
                                    final isCurrent =
                                        audioState.currentTrack?.url == url;
                                    final key = OfflineAudioService.trackKey(
                                      widget.moshaf.id,
                                      surah.paddedId,
                                    );
                                    final isOffline = downloadedSet.contains(
                                      key,
                                    );
                                    final dlProgress = progressMap[key];

                                    return Card(
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          14.r,
                                        ),
                                        side: BorderSide(
                                          color: isCurrent
                                              ? primary
                                              : primary.withOpacity(0.14),
                                          width: isCurrent ? 1.5 : 1,
                                        ),
                                      ),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor: isCurrent
                                              ? primary
                                              : primary.withOpacity(0.12),
                                          foregroundColor: isCurrent
                                              ? Colors.white
                                              : primary,
                                          child: Text(
                                            '${surah.number}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13.sp,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          'سورة ${surah.name}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15.sp,
                                            color: isCurrent ? primary : null,
                                          ),
                                        ),
                                        subtitle: Text(
                                          isOffline
                                              ? '${surah.revelationType} • محفوظة بدون إنترنت'
                                              : surah.revelationType,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: isOffline
                                                ? AppColorManager.success
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (dlProgress != null)
                                              SizedBox(
                                                width: 26.w,
                                                height: 26.w,
                                                child:
                                                    CircularProgressIndicator(
                                                      value: dlProgress,
                                                      strokeWidth: 2.5,
                                                      color: primary,
                                                    ),
                                              )
                                            else if (isOffline)
                                              IconButton(
                                                tooltip: 'محفوظة (اضغط للحذف)',
                                                icon: Icon(
                                                  Icons.offline_pin_rounded,
                                                  color:
                                                      AppColorManager.success,
                                                  size: 24.sp,
                                                ),
                                                onPressed: () =>
                                                    _confirmDeleteOffline(
                                                      surah,
                                                    ),
                                              )
                                            else
                                              IconButton(
                                                tooltip: 'تحميل للأوفلاين',
                                                icon: Icon(
                                                  Icons
                                                      .download_for_offline_outlined,
                                                  color: Colors.grey.shade600,
                                                  size: 24.sp,
                                                ),
                                                onPressed: () =>
                                                    _downloadSurah(surah),
                                              ),
                                            Icon(
                                              isCurrent && audioState.isPlaying
                                                  ? Icons.graphic_eq_rounded
                                                  : Icons
                                                        .play_circle_outline_rounded,
                                              color: primary,
                                              size: 28.sp,
                                            ),
                                          ],
                                        ),
                                        onTap: () => _playSurah(surah),
                                      ),
                                    );
                                  },
                                );
                              },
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
  }
}
