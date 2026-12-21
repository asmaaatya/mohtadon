import 'package:equatable/equatable.dart';

class DuaaModel extends Equatable {
  const DuaaModel({
    required this.category,
    required this.zekr,
    this.reference = '',
    this.description = '',
  });

  factory DuaaModel.fromJson(Map<String, dynamic> json) {
    return DuaaModel(
      category: (json['category'] ?? '').toString().trim(),
      zekr: (json['zekr'] ?? '').toString().trim(),
      reference: (json['reference'] ?? '').toString().trim(),
      description: (json['description'] ?? '').toString().trim(),
    );
  }

  final String category;
  final String zekr;
  final String reference;
  final String description;

  @override
  List<Object?> get props => [category, zekr, reference, description];
}
