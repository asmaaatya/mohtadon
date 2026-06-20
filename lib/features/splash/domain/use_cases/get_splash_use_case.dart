// GENERATED FILE - DO NOT EDIT

import 'package:equatable/equatable.dart';
import '../../splash.dart';

class GetSplashUseCase
    extends BaseUseCase<GetSplashResponse, GetSplashRequest> {
  GetSplashUseCase(this.repository);
  final BaseSplashRepository repository;

  @override
  Future<Result<GetSplashResponse>> call(GetSplashRequest params) async {
    return await repository.getSplash(params);
  }
}

class GetSplashRequest extends Equatable {
  const GetSplashRequest({required this.id});
  final int id;

  Map<String, dynamic> toJson() => {'id': id};

  @override
  List<Object?> get props => [id];
}

class GetSplashResponse extends Equatable {
  factory GetSplashResponse.fromJson(Map<String, dynamic> json) {
    return GetSplashResponse(id: json['id']);
  }

  const GetSplashResponse({required this.id});
  final int id;

  Map<String, dynamic> toJson() => {'id': id};

  @override
  List<Object?> get props => [id];
}
