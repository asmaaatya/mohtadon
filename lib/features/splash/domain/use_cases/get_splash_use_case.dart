// GENERATED FILE - DO NOT EDIT

import 'package:equatable/equatable.dart';
import '../../splash.dart';

class GetSplashUseCase
    extends BaseUseCase<GetSplashResponse, GetSplashRequest> {
  final BaseSplashRepository repository;

  GetSplashUseCase(this.repository);

  @override
  Future<Result<GetSplashResponse>> call(GetSplashRequest params) async {
    return await repository.getSplash(params);
  }
}

class GetSplashRequest extends Equatable {
  final int id;

  const GetSplashRequest({required this.id});

  Map<String, dynamic> toJson() => {'id': id};

  @override
  List<Object?> get props => [id];
}

class GetSplashResponse extends Equatable {
  final int id;

  const GetSplashResponse({required this.id});

  Map<String, dynamic> toJson() => {'id': id};

  factory GetSplashResponse.fromJson(Map<String, dynamic> json) {
    return GetSplashResponse(id: json['id']);
  }

  @override
  List<Object?> get props => [id];
}
