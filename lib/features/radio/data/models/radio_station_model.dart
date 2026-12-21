import 'package:equatable/equatable.dart';

class RadioStationModel extends Equatable {
  const RadioStationModel({required this.name, required this.url});

  factory RadioStationModel.fromJson(Map<String, dynamic> json) {
    return RadioStationModel(
      name: (json['name'] ?? '').toString().trim(),
      url: (json['url'] ?? '').toString().trim(),
    );
  }

  final String name;
  final String url;

  @override
  List<Object?> get props => [name, url];
}
