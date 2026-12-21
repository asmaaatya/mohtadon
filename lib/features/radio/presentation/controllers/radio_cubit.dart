import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/radio/data/models/radio_station_model.dart';

class RadioState extends Equatable {
  const RadioState({
    this.allStations = const [],
    this.filteredStations = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<RadioStationModel> allStations;
  final List<RadioStationModel> filteredStations;
  final bool isLoading;
  final String? errorMessage;

  RadioState copyWith({
    List<RadioStationModel>? allStations,
    List<RadioStationModel>? filteredStations,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RadioState(
      allStations: allStations ?? this.allStations,
      filteredStations: filteredStations ?? this.filteredStations,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allStations,
    filteredStations,
    isLoading,
    errorMessage,
  ];
}

class RadioCubit extends Cubit<RadioState> {
  RadioCubit({Dio? dio}) : _dio = dio ?? Dio(), super(const RadioState());

  final Dio _dio;
  static List<RadioStationModel>? _cachedStations;

  Future<void> loadStations({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedStations != null) {
      emit(
        state.copyWith(
          allStations: _cachedStations,
          filteredStations: _cachedStations,
          isLoading: false,
        ),
      );
      return;
    }

    emit(state.copyWith(isLoading: true));
    try {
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
      final stations = rawList
          .whereType<Map<String, dynamic>>()
          .map(RadioStationModel.fromJson)
          .where((s) => s.name.isNotEmpty && s.url.isNotEmpty)
          .toList();

      _cachedStations = stations;
      emit(
        state.copyWith(
          allStations: stations,
          filteredStations: stations,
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
    }
  }

  void search(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(filteredStations: state.allStations));
      return;
    }
    final filtered = state.allStations
        .where((s) => s.name.contains(trimmed))
        .toList();
    emit(state.copyWith(filteredStations: filtered));
  }
}
