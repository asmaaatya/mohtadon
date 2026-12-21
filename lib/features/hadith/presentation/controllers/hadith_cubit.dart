import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/core/constants/app_constants.dart';
import 'package:mohtadon/features/hadith/data/models/hadith_models.dart';

class HadithState extends Equatable {
  const HadithState({
    this.allChapters = const [],
    this.filteredChapters = const [],
    this.allHadiths = const [],
    this.filteredHadiths = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<HadithChapterModel> allChapters;
  final List<HadithChapterModel> filteredChapters;
  final List<HadithItemModel> allHadiths;
  final List<HadithItemModel> filteredHadiths;
  final bool isLoading;
  final String? errorMessage;

  HadithState copyWith({
    List<HadithChapterModel>? allChapters,
    List<HadithChapterModel>? filteredChapters,
    List<HadithItemModel>? allHadiths,
    List<HadithItemModel>? filteredHadiths,
    bool? isLoading,
    String? errorMessage,
  }) {
    return HadithState(
      allChapters: allChapters ?? this.allChapters,
      filteredChapters: filteredChapters ?? this.filteredChapters,
      allHadiths: allHadiths ?? this.allHadiths,
      filteredHadiths: filteredHadiths ?? this.filteredHadiths,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allChapters,
    filteredChapters,
    allHadiths,
    filteredHadiths,
    isLoading,
    errorMessage,
  ];
}

class HadithCubit extends Cubit<HadithState> {
  HadithCubit({Dio? dio}) : _dio = dio ?? Dio(), super(const HadithState());

  final Dio _dio;

  Future<void> loadBookChapters(String bookSlug) async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://www.hadithapi.com/api/$bookSlug/chapters',
        queryParameters: {'apiKey': AppConstants.hadithApiKey},
      );
      final rawList = response.data?['chapters'] as List<dynamic>? ?? const [];
      final chapters = rawList
          .whereType<Map<String, dynamic>>()
          .map(HadithChapterModel.fromJson)
          .where((c) => c.chapterArabic.isNotEmpty)
          .toList();
      emit(
        state.copyWith(
          allChapters: chapters,
          filteredChapters: chapters,
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'تعذر تحميل أبواب الكتاب. تحقق من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  void searchChapters(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(filteredChapters: state.allChapters));
      return;
    }
    final filtered = state.allChapters
        .where((c) => c.chapterArabic.contains(trimmed))
        .toList();
    emit(state.copyWith(filteredChapters: filtered));
  }

  Future<void> loadChapterHadiths({
    required String bookSlug,
    required int chapterNumber,
  }) async {
    emit(state.copyWith(isLoading: true));
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://www.hadithapi.com/api/hadiths',
        queryParameters: {
          'apiKey': AppConstants.hadithApiKey,
          'book': bookSlug,
          'chapter': chapterNumber,
          'paginate': 100,
        },
      );
      final hadithsObj = response.data?['hadiths'] as Map<String, dynamic>?;
      final rawList = hadithsObj?['data'] as List<dynamic>? ?? const [];
      final hadiths = rawList
          .whereType<Map<String, dynamic>>()
          .map(HadithItemModel.fromJson)
          .where((h) => h.hadithArabic.isNotEmpty)
          .toList();
      emit(
        state.copyWith(
          allHadiths: hadiths,
          filteredHadiths: hadiths,
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'تعذر تحميل أحاديث الباب. تحقق من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  void searchHadiths(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(filteredHadiths: state.allHadiths));
      return;
    }
    final filtered = state.allHadiths
        .where((h) => h.hadithArabic.contains(trimmed))
        .toList();
    emit(state.copyWith(filteredHadiths: filtered));
  }
}
