import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mohtadon/features/azkar/data/models/azkar_models.dart';

class AzkarState extends Equatable {
  const AzkarState({
    this.allCategories = const [],
    this.filteredCategories = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.errorMessage,
  });

  final List<AzkarCategoryModel> allCategories;
  final List<AzkarCategoryModel> filteredCategories;
  final bool isLoading;
  final String searchQuery;
  final String? errorMessage;

  AzkarState copyWith({
    List<AzkarCategoryModel>? allCategories,
    List<AzkarCategoryModel>? filteredCategories,
    bool? isLoading,
    String? searchQuery,
    String? errorMessage,
  }) {
    return AzkarState(
      allCategories: allCategories ?? this.allCategories,
      filteredCategories: filteredCategories ?? this.filteredCategories,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    allCategories,
    filteredCategories,
    isLoading,
    searchQuery,
    errorMessage,
  ];
}

class AzkarCubit extends Cubit<AzkarState> {
  AzkarCubit() : super(const AzkarState());

  Future<void> loadAzkar() async {
    if (state.allCategories.isNotEmpty) return;
    emit(state.copyWith(isLoading: true));
    try {
      final raw = await rootBundle.loadString('assets/azkar/azkar.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      final categories = decoded
          .whereType<Map<String, dynamic>>()
          .map(AzkarCategoryModel.fromJson)
          .toList();
      emit(
        state.copyWith(
          allCategories: categories,
          filteredCategories: categories,
          isLoading: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'حدث خطأ أثناء تحميل الأذكار',
        ),
      );
    }
  }

  void search(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(
        state.copyWith(
          searchQuery: '',
          filteredCategories: state.allCategories,
        ),
      );
      return;
    }
    final filtered = state.allCategories
        .where((c) => c.category.contains(trimmed))
        .toList();
    emit(state.copyWith(searchQuery: trimmed, filteredCategories: filtered));
  }
}
