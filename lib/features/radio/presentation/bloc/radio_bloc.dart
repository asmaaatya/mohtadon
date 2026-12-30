import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/radio/data/models/radio_station_model.dart';

sealed class RadioEvent extends Equatable {
  const RadioEvent();

  @override
  List<Object?> get props => [];
}

final class RadioStationsRequested extends RadioEvent {
  const RadioStationsRequested({this.forceRefresh = false, this.completer});

  final bool forceRefresh;
  final Completer<void>? completer;

  @override
  List<Object?> get props => [forceRefresh];
}

final class RadioCategorySelected extends RadioEvent {
  const RadioCategorySelected(this.category);

  final RadioCategory category;

  @override
  List<Object?> get props => [category];
}

final class RadioStationsSearched extends RadioEvent {
  const RadioStationsSearched(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class RadioState extends Equatable {
  const RadioState({
    this.allStations = const [],
    this.filteredStations = const [],
    this.selectedCategory = RadioCategory.all,
    this.searchQuery = '',
    this.isLoading = true,
    this.errorMessage,
  });

  final List<RadioStationModel> allStations;
  final List<RadioStationModel> filteredStations;
  final RadioCategory selectedCategory;
  final String searchQuery;
  final bool isLoading;
  final String? errorMessage;

  int countForCategory(RadioCategory category) {
    if (category == RadioCategory.all) return allStations.length;
    return allStations.where((s) => s.category == category).length;
  }

  RadioState copyWith({
    List<RadioStationModel>? allStations,
    List<RadioStationModel>? filteredStations,
    RadioCategory? selectedCategory,
    String? searchQuery,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RadioState(
      allStations: allStations ?? this.allStations,
      filteredStations: filteredStations ?? this.filteredStations,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allStations,
    filteredStations,
    selectedCategory,
    searchQuery,
    isLoading,
    errorMessage,
  ];
}

class RadioBloc extends Bloc<RadioEvent, RadioState> {
  RadioBloc({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 12),
            ),
          ),
      super(const RadioState()) {
    on<RadioStationsRequested>(_onStationsRequested);
    on<RadioCategorySelected>(_onCategorySelected);
    on<RadioStationsSearched>(_onStationsSearched);
  }

  final Dio _dio;
  static List<RadioStationModel>? _cachedStations;

  /// Staple stations guaranteed to be present in the thematic radio tab.
  static const List<RadioStationModel> _featuredStations = [
    RadioStationModel(
      name: 'إذاعة القرآن الكريم - القاهرة',
      url: 'https://stream.radiojar.com/8s5u5tpdtwzuv',
      category: RadioCategory.quranRadio,
    ),
  ];

  static void clearCache() => _cachedStations = null;

  Future<void> _onStationsRequested(
    RadioStationsRequested event,
    Emitter<RadioState> emit,
  ) async {
    try {
      if (!event.forceRefresh && _cachedStations != null) {
        emit(
          state.copyWith(
            allStations: _cachedStations,
            filteredStations: _applyFilters(
              _cachedStations!,
              state.selectedCategory,
              state.searchQuery,
            ),
            isLoading: false,
          ),
        );
        return;
      }

      emit(state.copyWith(isLoading: true));
      dynamic data;
      try {
        final res = await _dio.get<dynamic>(
          'https://mp3quran.net/api/v3/radios?language=ar',
        );
        data = res.data;
      } catch (_) {
        final res = await _dio.get<dynamic>(
          'https://www.mp3quran.net/api/radio-v2/radio_ar.json',
        );
        data = res.data;
      }

      final map = data is String
          ? jsonDecode(data) as Map<String, dynamic>
          : data as Map<String, dynamic>;
      final rawList = map['radios'] as List<dynamic>? ?? const [];
      final fetched = rawList
          .whereType<Map<String, dynamic>>()
          .map(RadioStationModel.fromJson)
          .where((s) => s.name.isNotEmpty && s.url.isNotEmpty)
          .toList();

      final combined = <RadioStationModel>[];
      final seenUrls = <String>{};
      for (final featured in _featuredStations) {
        if (seenUrls.add(featured.url)) {
          combined.add(featured);
        }
      }
      for (final station in fetched) {
        if (seenUrls.add(station.url)) {
          combined.add(station);
        }
      }

      _cachedStations = combined;
      emit(
        state.copyWith(
          allStations: combined,
          filteredStations: _applyFilters(
            combined,
            state.selectedCategory,
            state.searchQuery,
          ),
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'تعذر تحميل محطات الراديو. تحقق من الاتصال بالإنترنت.',
        ),
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  void _onCategorySelected(
    RadioCategorySelected event,
    Emitter<RadioState> emit,
  ) {
    emit(
      state.copyWith(
        selectedCategory: event.category,
        filteredStations: _applyFilters(
          state.allStations,
          event.category,
          state.searchQuery,
        ),
      ),
    );
  }

  void _onStationsSearched(
    RadioStationsSearched event,
    Emitter<RadioState> emit,
  ) {
    final trimmed = event.query.trim();
    emit(
      state.copyWith(
        searchQuery: trimmed,
        filteredStations: _applyFilters(
          state.allStations,
          state.selectedCategory,
          trimmed,
        ),
      ),
    );
  }

  List<RadioStationModel> _applyFilters(
    List<RadioStationModel> stations,
    RadioCategory category,
    String query,
  ) {
    return stations.where((s) {
      final matchesCat =
          category == RadioCategory.all || s.category == category;
      final matchesQuery = query.isEmpty || s.name.contains(query);
      return matchesCat && matchesQuery;
    }).toList();
  }
}
