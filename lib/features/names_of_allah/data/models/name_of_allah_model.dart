import 'package:equatable/equatable.dart';

class NameOfAllahModel extends Equatable {
  const NameOfAllahModel({
    required this.id,
    required this.name,
    required this.meaning,
  });

  factory NameOfAllahModel.fromJson(Map<String, dynamic> json) {
    return NameOfAllahModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString().trim(),
      meaning: (json['text'] ?? '').toString().trim(),
    );
  }

  final int id;
  final String name;
  final String meaning;

  @override
  List<Object?> get props => [id, name, meaning];
}
