import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/names_of_allah/data/models/name_of_allah_model.dart';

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

class NamesOfAllahCubit extends Cubit<NamesOfAllahState> {
  NamesOfAllahCubit() : super(const NamesOfAllahState());

  Future<void> loadNames() async {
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

  void search(String query) {
    final trimmed = query.trim();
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
