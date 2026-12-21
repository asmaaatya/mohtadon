import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/features/quran/data/models/quran_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranState extends Equatable {
  const QuranState({
    this.allChapters = const [],
    this.filteredChapters = const [],
    this.savedPages = const [],
    this.lastReadPage = 1,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<QuranChapterModel> allChapters;
  final List<QuranChapterModel> filteredChapters;
  final List<SavedQuranPageModel> savedPages;
  final int lastReadPage;
  final bool isLoading;
  final String? errorMessage;

  QuranState copyWith({
    List<QuranChapterModel>? allChapters,
    List<QuranChapterModel>? filteredChapters,
    List<SavedQuranPageModel>? savedPages,
    int? lastReadPage,
    bool? isLoading,
    String? errorMessage,
  }) {
    return QuranState(
      allChapters: allChapters ?? this.allChapters,
      filteredChapters: filteredChapters ?? this.filteredChapters,
      savedPages: savedPages ?? this.savedPages,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allChapters,
    filteredChapters,
    savedPages,
    lastReadPage,
    isLoading,
    errorMessage,
  ];
}

class QuranCubit extends Cubit<QuranState> {
  QuranCubit() : super(const QuranState());

  Future<void> init() async {
    emit(state.copyWith(isLoading: true));
    try {
      final raw = await rootBundle.loadString('assets/quran/quranDetails.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final rawChapters = decoded['chapters'] as List<dynamic>? ?? const [];
      final chapters = rawChapters
          .whereType<Map<String, dynamic>>()
          .map(QuranChapterModel.fromJson)
          .toList();

      final prefs = await SharedPreferences.getInstance();
      final saved = _readSavedPages(prefs);
      final lastPage = prefs.getInt(AppConstants.prefLastQuranPage) ?? 1;

      emit(
        state.copyWith(
          allChapters: chapters,
          filteredChapters: chapters,
          savedPages: saved,
          lastReadPage: lastPage.clamp(1, AppConstants.totalQuranPages),
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'حدث خطأ أثناء تحميل فهرس القرآن الكريم',
        ),
      );
    }
  }

  Future<void> refreshLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = _readSavedPages(prefs);
    final lastPage = prefs.getInt(AppConstants.prefLastQuranPage) ?? 1;
    emit(
      state.copyWith(
        savedPages: saved,
        lastReadPage: lastPage.clamp(1, AppConstants.totalQuranPages),
      ),
    );
  }

  void searchChapters(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(filteredChapters: state.allChapters));
      return;
    }
    final filtered = state.allChapters
        .where(
          (c) =>
              c.nameArabic.contains(trimmed) ||
              c.nameSimple.toLowerCase().contains(trimmed.toLowerCase()) ||
              c.id.toString() == trimmed,
        )
        .toList();
    emit(state.copyWith(filteredChapters: filtered));
  }

  Future<void> removeSavedPage(int pageNumber) async {
    final updated = state.savedPages
        .where((p) => p.pageNumber != pageNumber)
        .toList();
    await _writeSavedPages(updated);
    emit(state.copyWith(savedPages: updated));
  }

  static Future<bool> isPageSaved(int pageNumber) async {
    final prefs = await SharedPreferences.getInstance();
    return _readSavedPages(prefs).any((p) => p.pageNumber == pageNumber);
  }

  static Future<bool> toggleSavedPage(SavedQuranPageModel model) async {
    final prefs = await SharedPreferences.getInstance();
    final list = _readSavedPages(prefs);
    final idx = list.indexWhere((p) => p.pageNumber == model.pageNumber);
    var isNowSaved = false;
    if (idx >= 0) {
      list.removeAt(idx);
      isNowSaved = false;
    } else {
      list.insert(0, model);
      isNowSaved = true;
    }
    await prefs.setString(
      AppConstants.prefSavedQuranPages,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    return isNowSaved;
  }

  static Future<void> saveLastReadPage(int pageNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.prefLastQuranPage, pageNumber);
  }

  static List<SavedQuranPageModel> _readSavedPages(SharedPreferences prefs) {
    final raw = prefs.getString(AppConstants.prefSavedQuranPages);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SavedQuranPageModel.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeSavedPages(List<SavedQuranPageModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.prefSavedQuranPages,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}
