import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KidsCornerState extends Equatable {
  const KidsCornerState({
    this.isEnabled = false,
    this.childName = 'بطل مهتدون',
    this.stars = 0,
    this.todayDateKey = '',
    this.todayCompletedSteps = const [],
    this.todayCompletedAzkar = const [],
    this.todayCompletedPrayers = const [],
    this.todayQuranAyatCount = 0,
    this.totalQuranSessions = 0,
    this.completedKidsSurahs = const [],
    this.activeDaysKeys = const [],
    this.completedStoryIds = const [],
    this.weeklyHighlights = const [],
    this.goodThingToday = '',
  });

  factory KidsCornerState.fromJson(Map<String, dynamic> json) {
    List<String> strList(String key) =>
        (json[key] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();

    return KidsCornerState(
      isEnabled: json['isEnabled'] == true,
      childName: (json['childName'] ?? 'بطل مهتدون').toString(),
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      todayDateKey: (json['todayDateKey'] ?? '').toString(),
      todayCompletedSteps: strList('todayCompletedSteps'),
      todayCompletedAzkar: strList('todayCompletedAzkar'),
      todayCompletedPrayers: strList('todayCompletedPrayers'),
      todayQuranAyatCount: (json['todayQuranAyatCount'] as num?)?.toInt() ?? 0,
      totalQuranSessions: (json['totalQuranSessions'] as num?)?.toInt() ?? 0,
      completedKidsSurahs: strList('completedKidsSurahs'),
      activeDaysKeys: strList('activeDaysKeys'),
      completedStoryIds: strList('completedStoryIds'),
      weeklyHighlights: strList('weeklyHighlights'),
      goodThingToday: (json['goodThingToday'] ?? '').toString(),
    );
  }

  final bool isEnabled;
  final String childName;
  final int stars;
  final String todayDateKey;
  final List<String> todayCompletedSteps;
  final List<String> todayCompletedAzkar;
  final List<String> todayCompletedPrayers;
  final int todayQuranAyatCount;
  final int totalQuranSessions;
  final List<String> completedKidsSurahs;
  final List<String> activeDaysKeys;
  final List<String> completedStoryIds;
  final List<String> weeklyHighlights;
  final String goodThingToday;

  int get activeDaysCount => activeDaysKeys.length;

  Map<String, dynamic> toJson() => {
    'isEnabled': isEnabled,
    'childName': childName,
    'stars': stars,
    'todayDateKey': todayDateKey,
    'todayCompletedSteps': todayCompletedSteps,
    'todayCompletedAzkar': todayCompletedAzkar,
    'todayCompletedPrayers': todayCompletedPrayers,
    'todayQuranAyatCount': todayQuranAyatCount,
    'totalQuranSessions': totalQuranSessions,
    'completedKidsSurahs': completedKidsSurahs,
    'activeDaysKeys': activeDaysKeys,
    'completedStoryIds': completedStoryIds,
    'weeklyHighlights': weeklyHighlights,
    'goodThingToday': goodThingToday,
  };

  KidsCornerState copyWith({
    bool? isEnabled,
    String? childName,
    int? stars,
    String? todayDateKey,
    List<String>? todayCompletedSteps,
    List<String>? todayCompletedAzkar,
    List<String>? todayCompletedPrayers,
    int? todayQuranAyatCount,
    int? totalQuranSessions,
    List<String>? completedKidsSurahs,
    List<String>? activeDaysKeys,
    List<String>? completedStoryIds,
    List<String>? weeklyHighlights,
    String? goodThingToday,
  }) {
    return KidsCornerState(
      isEnabled: isEnabled ?? this.isEnabled,
      childName: childName ?? this.childName,
      stars: stars ?? this.stars,
      todayDateKey: todayDateKey ?? this.todayDateKey,
      todayCompletedSteps: todayCompletedSteps ?? this.todayCompletedSteps,
      todayCompletedAzkar: todayCompletedAzkar ?? this.todayCompletedAzkar,
      todayCompletedPrayers:
          todayCompletedPrayers ?? this.todayCompletedPrayers,
      todayQuranAyatCount: todayQuranAyatCount ?? this.todayQuranAyatCount,
      totalQuranSessions: totalQuranSessions ?? this.totalQuranSessions,
      completedKidsSurahs: completedKidsSurahs ?? this.completedKidsSurahs,
      activeDaysKeys: activeDaysKeys ?? this.activeDaysKeys,
      completedStoryIds: completedStoryIds ?? this.completedStoryIds,
      weeklyHighlights: weeklyHighlights ?? this.weeklyHighlights,
      goodThingToday: goodThingToday ?? this.goodThingToday,
    );
  }

  @override
  List<Object?> get props => [
    isEnabled,
    childName,
    stars,
    todayDateKey,
    todayCompletedSteps,
    todayCompletedAzkar,
    todayCompletedPrayers,
    todayQuranAyatCount,
    totalQuranSessions,
    completedKidsSurahs,
    activeDaysKeys,
    completedStoryIds,
    weeklyHighlights,
    goodThingToday,
  ];
}

class KidsCornerService {
  static const String _prefKey = 'kids_corner_state_v1';

  final ValueNotifier<KidsCornerState> state = ValueNotifier(
    const KidsCornerState(),
  );

  bool _loaded = false;

  static String todayKey() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<void> init() async {
    if (_loaded) {
      await _syncDay();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        state.value = KidsCornerState.fromJson(map);
      } catch (_) {
        state.value = const KidsCornerState();
      }
    }
    _loaded = true;
    await _syncDay();
  }

  Future<void> _syncDay() async {
    final key = todayKey();
    if (state.value.todayDateKey != key) {
      await _persist(
        state.value.copyWith(
          todayDateKey: key,
          todayCompletedSteps: const [],
          todayCompletedAzkar: const [],
          todayCompletedPrayers: const [],
          todayQuranAyatCount: 0,
          goodThingToday: '',
        ),
      );
    }
  }

  Future<void> setEnabled(bool enabled) async {
    await _persist(state.value.copyWith(isEnabled: enabled));
  }

  Future<void> setChildName(String name) async {
    final trimmed = name.trim();
    await _persist(
      state.value.copyWith(childName: trimmed.isEmpty ? 'بطل مهتدون' : trimmed),
    );
  }

  /// Toggles one of the 5 daily prayers for the child.
  /// Returns `true` when marked completed (so UI can play a celebration!).
  Future<bool> toggleKidsPrayer({
    required String prayerKey,
    required String prayerArabicName,
  }) async {
    await _syncDay();
    final current = state.value;
    final key = todayKey();
    final prayers = List<String>.from(current.todayCompletedPrayers);

    if (prayers.contains(prayerKey)) {
      prayers.remove(prayerKey);
      await _persist(current.copyWith(todayCompletedPrayers: prayers));
      return false;
    }

    prayers.add(prayerKey);
    final completedAllFive = prayers.length >= 5;
    final earnedStars = completedAllFive ? 2 : 1;
    final activeDays = _addActiveDay(current.activeDaysKeys, key);
    final highlights = _addHighlight(
      current.weeklyHighlights,
      completedAllFive
          ? 'ما شاء الله! حافظ على صلواته الخمس اليوم 🕌'
          : 'صلى صلاة $prayerArabicName بفرح والتزام',
    );

    await _persist(
      current.copyWith(
        todayDateKey: key,
        stars: current.stars + earnedStars,
        todayCompletedPrayers: prayers,
        activeDaysKeys: activeDays,
        weeklyHighlights: highlights,
      ),
    );
    return true;
  }

  /// Records reading a short Juz Amma surah in Kids Corner.
  Future<void> completeKidsSurah({
    required String surahId,
    required String surahTitle,
    required int ayatCount,
  }) async {
    await _syncDay();
    final current = state.value;
    final key = todayKey();
    final surahs = List<String>.from(current.completedKidsSurahs);
    final isFirst = !surahs.contains(surahId);
    if (isFirst) {
      surahs.add(surahId);
    }

    final activeDays = _addActiveDay(current.activeDaysKeys, key);
    final highlights = _addHighlight(
      current.weeklyHighlights,
      'قرأ $surahTitle بصوت جميل وتركيز 📖',
    );

    await _persist(
      current.copyWith(
        todayDateKey: key,
        stars: current.stars + (isFirst ? 2 : 1),
        todayQuranAyatCount: current.todayQuranAyatCount + ayatCount,
        totalQuranSessions: current.totalQuranSessions + 1,
        completedKidsSurahs: surahs,
        activeDaysKeys: activeDays,
        weeklyHighlights: highlights,
      ),
    );
  }

  /// Records quick Quran reading (e.g. reading with mom/dad from the Mushaf).
  Future<void> logQuickQuranReading({
    required int ayatCount,
    required String label,
  }) async {
    await _syncDay();
    final current = state.value;
    final key = todayKey();
    final activeDays = _addActiveDay(current.activeDaysKeys, key);
    final highlights = _addHighlight(
      current.weeklyHighlights,
      'قرأ من القرآن الكريم اليوم ($label) 🌟',
    );

    await _persist(
      current.copyWith(
        todayDateKey: key,
        stars: current.stars + (ayatCount >= 10 ? 2 : 1),
        todayQuranAyatCount: current.todayQuranAyatCount + ayatCount,
        totalQuranSessions: current.totalQuranSessions + 1,
        activeDaysKeys: activeDays,
        weeklyHighlights: highlights,
      ),
    );
  }

  Future<void> completeZekr({
    required String zekrId,
    required String situationTitle,
  }) async {
    await _syncDay();
    final current = state.value;
    final key = todayKey();

    final todayAzkar = List<String>.from(current.todayCompletedAzkar);
    final isNewToday = !todayAzkar.contains(zekrId);
    if (isNewToday) {
      todayAzkar.add(zekrId);
    }

    final activeDays = _addActiveDay(current.activeDaysKeys, key);
    final highlights = _addHighlight(
      current.weeklyHighlights,
      'قرأ ذكر «$situationTitle» بصوته الجميل',
    );

    await _persist(
      current.copyWith(
        todayDateKey: key,
        stars: current.stars + 1,
        todayCompletedAzkar: todayAzkar,
        activeDaysKeys: activeDays,
        weeklyHighlights: highlights,
      ),
    );
  }

  Future<void> saveGoodThingToday(String text) async {
    await _syncDay();
    final trimmed = text.trim();
    final highlights = trimmed.isNotEmpty
        ? _addHighlight(
            state.value.weeklyHighlights,
            'شارك أجمل لحظة في يومه: «$trimmed»',
          )
        : state.value.weeklyHighlights;

    await _persist(
      state.value.copyWith(
        goodThingToday: trimmed,
        weeklyHighlights: highlights,
      ),
    );
  }

  Future<void> toggleSmallStep({
    required String stepId,
    required String parentHighlightText,
  }) async {
    await _syncDay();
    final current = state.value;
    final key = todayKey();
    final steps = List<String>.from(current.todayCompletedSteps);

    if (steps.contains(stepId)) {
      steps.remove(stepId);
      await _persist(current.copyWith(todayCompletedSteps: steps));
      return;
    }

    steps.add(stepId);
    final activeDays = _addActiveDay(current.activeDaysKeys, key);
    final highlights = _addHighlight(
      current.weeklyHighlights,
      parentHighlightText,
    );

    await _persist(
      current.copyWith(
        todayDateKey: key,
        stars: current.stars + 1,
        todayCompletedSteps: steps,
        activeDaysKeys: activeDays,
        weeklyHighlights: highlights,
      ),
    );
  }

  Future<void> completeStory({
    required String storyId,
    required String storyTitle,
  }) async {
    await _syncDay();
    final current = state.value;
    final key = todayKey();
    final stories = List<String>.from(current.completedStoryIds);
    final isFirst = !stories.contains(storyId);
    if (isFirst) {
      stories.add(storyId);
    }

    final activeDays = _addActiveDay(current.activeDaysKeys, key);
    final highlights = _addHighlight(
      current.weeklyHighlights,
      'أنهى قصة «$storyTitle» وتفاعل مع سؤالها',
    );

    await _persist(
      current.copyWith(
        todayDateKey: key,
        stars: current.stars + (isFirst ? 2 : 1),
        completedStoryIds: stories,
        activeDaysKeys: activeDays,
        weeklyHighlights: highlights,
      ),
    );
  }

  Future<void> rewardGameWin({
    required String gameName,
    int earnedStars = 2,
  }) async {
    await _syncDay();
    final current = state.value;
    final key = todayKey();
    final activeDays = _addActiveDay(current.activeDaysKeys, key);
    final highlights = _addHighlight(
      current.weeklyHighlights,
      'لعب لعبة «$gameName» وتعلّم منها بحماس',
    );

    await _persist(
      current.copyWith(
        todayDateKey: key,
        stars: current.stars + earnedStars,
        activeDaysKeys: activeDays,
        weeklyHighlights: highlights,
      ),
    );
  }

  List<String> _addActiveDay(List<String> existing, String key) {
    if (existing.contains(key)) return existing;
    return [...existing, key];
  }

  List<String> _addHighlight(List<String> existing, String entry) {
    final updated = List<String>.from(existing)..remove(entry);
    updated.insert(0, entry);
    return updated.take(12).toList();
  }

  Future<void> _persist(KidsCornerState next) async {
    state.value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(next.toJson()));
  }
}
