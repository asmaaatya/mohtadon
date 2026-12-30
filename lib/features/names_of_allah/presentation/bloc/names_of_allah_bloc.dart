import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/names_of_allah/data/models/name_of_allah_model.dart';

sealed class NamesOfAllahEvent extends Equatable {
  const NamesOfAllahEvent();

  @override
  List<Object?> get props => [];
}

final class NamesOfAllahLoaded extends NamesOfAllahEvent {
  const NamesOfAllahLoaded();
}

final class NamesOfAllahSearched extends NamesOfAllahEvent {
  const NamesOfAllahSearched(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class NamesOfAllahState extends Equatable {
  const NamesOfAllahState({
    this.allNames = const [],
    this.filteredNames = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<NameOfAllahModel> allNames;
  final List<NameOfAllahModel> filteredNames;
  final bool isLoading;
  final String? errorMessage;

  NamesOfAllahState copyWith({
    List<NameOfAllahModel>? allNames,
    List<NameOfAllahModel>? filteredNames,
    bool? isLoading,
    String? errorMessage,
  }) {
    return NamesOfAllahState(
      allNames: allNames ?? this.allNames,
      filteredNames: filteredNames ?? this.filteredNames,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [allNames, filteredNames, isLoading, errorMessage];
}

class NamesOfAllahBloc extends Bloc<NamesOfAllahEvent, NamesOfAllahState> {
  NamesOfAllahBloc() : super(const NamesOfAllahState()) {
    on<NamesOfAllahLoaded>(_onLoaded);
    on<NamesOfAllahSearched>(_onSearched);
  }

  Future<void> _onLoaded(
    NamesOfAllahLoaded event,
    Emitter<NamesOfAllahState> emit,
  ) async {
    if (state.allNames.isNotEmpty) return;
    emit(state.copyWith(isLoading: true));
    try {
      final raw = await rootBundle.loadString(
        'assets/name_of_allah/names.json',
      );
      final decoded = jsonDecode(raw) as List<dynamic>;
      final list = decoded
          .whereType<Map<String, dynamic>>()
          .map(NameOfAllahModel.fromJson)
          .toList();
      emit(
        state.copyWith(allNames: list, filteredNames: list, isLoading: false),
      );
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'حدث خطأ أثناء تحميل أسماء الله الحسنى',
        ),
      );
    }
  }

  void _onSearched(
    NamesOfAllahSearched event,
    Emitter<NamesOfAllahState> emit,
  ) {
    final trimmed = event.query.trim();
    if (trimmed.isEmpty) {
      emit(state.copyWith(filteredNames: state.allNames));
      return;
    }
    final filtered = state.allNames
        .where((n) => n.name.contains(trimmed) || n.meaning.contains(trimmed))
        .toList();
    emit(state.copyWith(filteredNames: filtered));
  }
}
