import 'package:equatable/equatable.dart';

class SalahItemModel extends Equatable {
  const SalahItemModel({
    required this.key,
    required this.arabicName,
    required this.time,
    required this.isPerformed,
    required this.isEditable,
  });

  final String key;
  final String arabicName;
  final String time;
  final bool isPerformed;
  final bool isEditable;

  SalahItemModel copyWith({bool? isPerformed, String? time}) {
    return SalahItemModel(
      key: key,
      arabicName: arabicName,
      time: time ?? this.time,
      isPerformed: isPerformed ?? this.isPerformed,
      isEditable: isEditable,
    );
  }

  @override
  List<Object?> get props => [key, arabicName, time, isPerformed, isEditable];
}
