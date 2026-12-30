import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/duaa/data/models/duaa_model.dart';

sealed class DuaaEvent extends Equatable {
  const DuaaEvent();

  @override
  List<Object?> get props => [];
}

final class DuaasLoaded extends DuaaEvent {
  const DuaasLoaded();
}

final class DuaasSearched extends DuaaEvent {
  const DuaasSearched(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class DuaaState extends Equatable {
  const DuaaState({
    this.allDuaas = const [],
    this.filteredDuaas = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.errorMessage,
  });

  final List<DuaaModel> allDuaas;
  final List<DuaaModel> filteredDuaas;
  final bool isLoading;
  final String searchQuery;
  final String? errorMessage;

  DuaaState copyWith({
    List<DuaaModel>? allDuaas,
    List<DuaaModel>? filteredDuaas,
    bool? isLoading,
    String? searchQuery,
    String? errorMessage,
  }) {
    return DuaaState(
      allDuaas: allDuaas ?? this.allDuaas,
      filteredDuaas: filteredDuaas ?? this.filteredDuaas,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allDuaas,
    filteredDuaas,
    isLoading,
    searchQuery,
    errorMessage,
  ];
}

class DuaaBloc extends Bloc<DuaaEvent, DuaaState> {
  DuaaBloc() : super(const DuaaState()) {
    on<DuaasLoaded>(_onLoaded);
    on<DuaasSearched>(_onSearched);
  }

  Future<void> _onLoaded(DuaasLoaded event, Emitter<DuaaState> emit) async {
    if (state.allDuaas.isNotEmpty) return;
    emit(state.copyWith(isLoading: true));
    try {
      final raw = await rootBundle.loadString('assets/duaa/duaa2.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded
          .whereType<Map<String, dynamic>>()
          .map(DuaaModel.fromJson)
          .where((d) => d.category.isNotEmpty && d.zekr.isNotEmpty)
          .toList();
      emit(
        state.copyWith(allDuaas: list, filteredDuaas: list, isLoading: false),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'حدث خطأ أثناء تحميل الأدعية',
        ),
      );
    }
  }

  void _onSearched(DuaasSearched event, Emitter<DuaaState> emit) {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(searchQuery: '', filteredDuaas: state.allDuaas));
      return;
    }
    final filtered = state.allDuaas
        .where((d) => d.category.contains(trimmed) || d.zekr.contains(trimmed))
        .toList();
    emit(state.copyWith(searchQuery: trimmed, filteredDuaas: filtered));
  }
}
