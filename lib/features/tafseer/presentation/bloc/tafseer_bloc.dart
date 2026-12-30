import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/tafseer/data/models/tafseer_models.dart';

List<TafseerSurahModel> _parseSurahs(String raw) {
  final decoded = jsonDecode(raw) as List<dynamic>;
  return decoded
      .whereType<Map<String, dynamic>>()
      .map(TafseerSurahModel.fromJson)
      .toList();
}

Map<int, Map<int, String>> _parseTafseerBySura(String raw) {
  final decoded = jsonDecode(raw) as List<dynamic>;
  final result = <int, Map<int, String>>{};
  for (final item in decoded) {
    if (item is! Map<String, dynamic>) continue;
    final sura =
        (item['sura'] as num?)?.toInt() ??
        int.tryParse(item['sura']?.toString() ?? '') ??
        0;
    final aya =
        (item['aya'] as num?)?.toInt() ??
        int.tryParse(item['aya']?.toString() ?? '') ??
        0;
    final text = (item['text'] ?? '').toString();
    if (sura > 0 && aya > 0) {
      (result[sura] ??= <int, String>{})[aya] = text;
    }
  }
  return result;
}

sealed class TafseerEvent extends Equatable {
  const TafseerEvent();

  @override
  List<Object?> get props => [];
}

final class TafseerSurahsLoaded extends TafseerEvent {
  const TafseerSurahsLoaded();
}

final class TafseerSurahsSearched extends TafseerEvent {
  const TafseerSurahsSearched(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TafseerSurahRequested extends TafseerEvent {
  const TafseerSurahRequested(this.surah);

  final TafseerSurahModel surah;

  @override
  List<Object?> get props => [surah.id];
}

class TafseerState extends Equatable {
  const TafseerState({
    this.allSurahs = const [],
    this.filteredSurahs = const [],
    this.isLoadingSurahs = false,
    this.isLoadingTafseer = false,
    this.currentSurahTafseer = const [],
    this.errorMessage,
  });

  final List<TafseerSurahModel> allSurahs;
  final List<TafseerSurahModel> filteredSurahs;
  final bool isLoadingSurahs;
  final bool isLoadingTafseer;
  final List<AyahTafseerItem> currentSurahTafseer;
  final String? errorMessage;

  TafseerState copyWith({
    List<TafseerSurahModel>? allSurahs,
    List<TafseerSurahModel>? filteredSurahs,
    bool? isLoadingSurahs,
    bool? isLoadingTafseer,
    List<AyahTafseerItem>? currentSurahTafseer,
    String? errorMessage,
  }) {
    return TafseerState(
      allSurahs: allSurahs ?? this.allSurahs,
      filteredSurahs: filteredSurahs ?? this.filteredSurahs,
      isLoadingSurahs: isLoadingSurahs ?? this.isLoadingSurahs,
      isLoadingTafseer: isLoadingTafseer ?? this.isLoadingTafseer,
      currentSurahTafseer: currentSurahTafseer ?? this.currentSurahTafseer,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allSurahs,
    filteredSurahs,
    isLoadingSurahs,
    isLoadingTafseer,
    currentSurahTafseer,
    errorMessage,
  ];
}

class TafseerBloc extends Bloc<TafseerEvent, TafseerState> {
  TafseerBloc() : super(const TafseerState()) {
    on<TafseerSurahsLoaded>(_onSurahsLoaded);
    on<TafseerSurahsSearched>(_onSurahsSearched);
    on<TafseerSurahRequested>(_onSurahRequested);
  }

  static List<TafseerSurahModel>? _cachedSurahs;
  static Map<int, Map<int, String>>? _cachedTafseer;

  Future<void> _onSurahsLoaded(
    TafseerSurahsLoaded event,
    Emitter<TafseerState> emit,
  ) async {
    if (_cachedSurahs != null) {
      emit(
        state.copyWith(
          allSurahs: _cachedSurahs,
          filteredSurahs: _cachedSurahs,
          isLoadingSurahs: false,
        ),
      );
      return;
    }

    emit(state.copyWith(isLoadingSurahs: true));
    try {
      final raw = await rootBundle.loadString('assets/quran/Quran.json');
      final surahs = await compute(_parseSurahs, raw);
      _cachedSurahs = surahs;
      emit(
        state.copyWith(
          allSurahs: surahs,
          filteredSurahs: surahs,
          isLoadingSurahs: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoadingSurahs: false,
          errorMessage: 'حدث خطأ أثناء تحميل قائمة السور',
        ),
      );
    }
  }

  void _onSurahsSearched(
    TafseerSurahsSearched event,
    Emitter<TafseerState> emit,
  ) {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(filteredSurahs: state.allSurahs));
      return;
    }
    final filtered = state.allSurahs
        .where((s) => s.name.contains(trimmed) || s.id.toString() == trimmed)
        .toList();
    emit(state.copyWith(filteredSurahs: filtered));
  }

  Future<void> _onSurahRequested(
    TafseerSurahRequested event,
    Emitter<TafseerState> emit,
  ) async {
    final surah = event.surah;
    emit(state.copyWith(isLoadingTafseer: true, currentSurahTafseer: const []));
    try {
      if (_cachedTafseer == null) {
        final raw = await rootBundle.loadString(
          'assets/tafseer/ar_muyassar.json',
        );
        _cachedTafseer = await compute(_parseTafseerBySura, raw);
      }

      final surahMap = _cachedTafseer![surah.id] ?? const <int, String>{};
      final items = <AyahTafseerItem>[];
      for (var i = 0; i < surah.ayat.length; i++) {
        final ayaNum = i + 1;
        items.add(
          AyahTafseerItem(
            ayahNumber: ayaNum,
            ayahText: surah.ayat[i],
            tafseerText: surahMap[ayaNum] ?? 'لا يتوفر تفسير لهذه الآية.',
          ),
        );
      }

      emit(state.copyWith(isLoadingTafseer: false, currentSurahTafseer: items));
    } catch (_) {
      emit(
        state.copyWith(
          isLoadingTafseer: false,
          errorMessage: 'حدث خطأ أثناء تحميل التفسير الميسّر',
        ),
      );
    }
  }
}
