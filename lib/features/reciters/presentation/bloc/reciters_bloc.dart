import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/reciters/data/models/reciter_models.dart';

sealed class RecitersEvent extends Equatable {
  const RecitersEvent();

  @override
  List<Object?> get props => [];
}

final class RecitersRequested extends RecitersEvent {
  const RecitersRequested({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

final class RecitersSearched extends RecitersEvent {
  const RecitersSearched(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class RecitersState extends Equatable {
  const RecitersState({
    this.allReciters = const [],
    this.filteredReciters = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<ReciterModel> allReciters;
  final List<ReciterModel> filteredReciters;
  final bool isLoading;
  final String? errorMessage;

  RecitersState copyWith({
    List<ReciterModel>? allReciters,
    List<ReciterModel>? filteredReciters,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RecitersState(
      allReciters: allReciters ?? this.allReciters,
      filteredReciters: filteredReciters ?? this.filteredReciters,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allReciters,
    filteredReciters,
    isLoading,
    errorMessage,
  ];
}

class RecitersBloc extends Bloc<RecitersEvent, RecitersState> {
  RecitersBloc({Dio? dio}) : _dio = dio ?? Dio(), super(const RecitersState()) {
    on<RecitersRequested>(_onRequested);
    on<RecitersSearched>(_onSearched);
  }

  final Dio _dio;
  static List<ReciterModel>? _cachedReciters;

  Future<void> _onRequested(
    RecitersRequested event,
    Emitter<RecitersState> emit,
  ) async {
    if (!event.forceRefresh && _cachedReciters != null) {
      emit(
        state.copyWith(
          allReciters: _cachedReciters,
          filteredReciters: _cachedReciters,
          isLoading: false,
        ),
      );
      return;
    }

    emit(state.copyWith(isLoading: true));
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://www.mp3quran.net/api/v3/reciters',
        queryParameters: {'language': 'ar'},
      );
      final rawList = response.data?['reciters'] as List<dynamic>? ?? const [];
      final reciters = rawList
          .whereType<Map<String, dynamic>>()
          .map(ReciterModel.fromJson)
          .where((r) => r.moshafs.isNotEmpty)
          .toList();
      _cachedReciters = reciters;
      emit(
        state.copyWith(
          allReciters: reciters,
          filteredReciters: reciters,
          isLoading: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'تعذر تحميل قائمة القرّاء. تحقق من الاتصال بالإنترنت.',
        ),
      );
    }
  }

  void _onSearched(RecitersSearched event, Emitter<RecitersState> emit) {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(filteredReciters: state.allReciters));
      return;
    }
    final filtered = state.allReciters
        .where((r) => r.name.contains(trimmed))
        .toList();
    emit(state.copyWith(filteredReciters: filtered));
  }
}
