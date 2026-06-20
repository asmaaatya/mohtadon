// GENERATED FILE - DO NOT EDIT

import '../../splash.dart';

class SplashModel extends SplashEntity {
  const SplashModel({required super.id, required super.name});

  factory SplashModel.fromJson(Map<String, dynamic> json) =>
      SplashModel(id: json['id'], name: json['name']);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
