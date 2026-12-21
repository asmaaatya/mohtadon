import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/core/services/audio_player_service.dart';
import 'package:mohtadon/core/services/services_locator.dart';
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

  void _filter(String query) {
    final trimmed = query.trim();
    setState(() {
      if (trimmed.isEmpty) {
        _filteredSurahs = _allSurahs;
      } else {
        _filteredSurahs = _allSurahs
            .where(
              (s) => s.name.contains(trimmed) || s.number.toString() == trimmed,
            )
            .toList();
      }
    });
  }

  void _playSurah(SurahMetaInfo surah) {
    final tracks = _allSurahs
        .map(
          (s) => AudioTrack(
            title: 'سورة ${s.name}',
            subtitle: '${widget.moshaf.reciterName} • ${widget.moshaf.name}',
            url: widget.moshaf.buildSurahAudioUrl(s.paddedId),
          ),
        )
        .toList();
    final initialIndex = _allSurahs.indexWhere((s) => s.number == surah.number);
    unawaited(
      di<AudioPlayerService>().playPlaylist(
        tracks,
        initialIndex: initialIndex < 0 ? 0 : initialIndex,
      ),
    );
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AudioPlayerScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final audioService = di<AudioPlayerService>();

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
                  onChanged: _filter,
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
                    _filter('');
                  }
                });
              },
            ),
          ],
        ),
        body: ValueListenableBuilder<AppAudioState>(
          valueListenable: audioService.state,
          builder: (context, audioState, _) {
            return ListView.separated(
              padding: EdgeInsets.all(16.w),
              itemCount: _filteredSurahs.length,
              separatorBuilder: (_, _) => SizedBox(height: 10.h),
              itemBuilder: (context, index) {
                final surah = _filteredSurahs[index];
                final url = widget.moshaf.buildSurahAudioUrl(surah.paddedId);
                final isCurrent = audioState.currentTrack?.url == url;

                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                    side: BorderSide(
                      color: isCurrent ? primary : primary.withOpacity(0.14),
                      width: isCurrent ? 1.5 : 1,
                    ),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isCurrent
                          ? primary
                          : primary.withOpacity(0.12),
                      foregroundColor: isCurrent ? Colors.white : primary,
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
                      surah.revelationType,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    trailing: Icon(
                      isCurrent && audioState.isPlaying
                          ? Icons.graphic_eq_rounded
                          : Icons.play_circle_outline_rounded,
                      color: primary,
                      size: 28.sp,
                    ),
                    onTap: () => _playSurah(surah),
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
