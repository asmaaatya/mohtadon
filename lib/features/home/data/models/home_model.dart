// GENERATED FILE - DO NOT EDIT

import '../../home.dart';

class HomeModel extends HomeEntity {
  const HomeModel({required super.id, required super.name});

  factory HomeModel.fromJson(Map<String, dynamic> json) =>
      HomeModel(id: json['id'], name: json['name']);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
