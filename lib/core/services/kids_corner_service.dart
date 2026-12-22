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
