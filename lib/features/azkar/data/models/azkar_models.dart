import 'package:equatable/equatable.dart';

class ZekrItemModel extends Equatable {
  const ZekrItemModel({
    required this.id,
    required this.text,
    required this.count,
  });

  factory ZekrItemModel.fromJson(Map<String, dynamic> json) {
    final rawCount = json['count'];
    final parsedCount = rawCount is num
        ? rawCount.toInt()
        : int.tryParse(rawCount?.toString() ?? '') ?? 1;
    return ZekrItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      text: (json['text'] ?? '').toString().trim(),
      count: parsedCount < 1 ? 1 : parsedCount,
    );
  }

  final int id;
  final String text;
  final int count;

  @override
  List<Object?> get props => [id, text, count];
}

class AzkarCategoryModel extends Equatable {
  const AzkarCategoryModel({
    required this.id,
    required this.category,
    required this.items,
  });

  factory AzkarCategoryModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['array'] as List<dynamic>? ?? const [];
    return AzkarCategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      category: (json['category'] ?? '').toString().trim(),
      items: rawList
          .whereType<Map<String, dynamic>>()
          .map(ZekrItemModel.fromJson)
          .toList(),
    );
  }

  final int id;
  final String category;
  final List<ZekrItemModel> items;

  @override
  List<Object?> get props => [id, category, items];
}
