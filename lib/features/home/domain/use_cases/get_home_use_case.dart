// GENERATED FILE - DO NOT EDIT

import 'package:equatable/equatable.dart';
import '../../home.dart';

class GetHomeUseCase extends BaseUseCase<GetHomeResponse, GetHomeRequest> {

  GetHomeUseCase(this.repository);
  final BaseHomeRepository repository;

  @override
  Future<Result<GetHomeResponse>> call(GetHomeRequest params) async {
    return await repository.getHome(params);
  }
}

class GetHomeRequest extends Equatable {
  const GetHomeRequest({required this.id});
  final int id;

  Map<String, dynamic> toJson() => {'id': id};

  @override
  List<Object?> get props => [id];
}

class GetHomeResponse extends Equatable {
  factory GetHomeResponse.fromJson(Map<String, dynamic> json) {
    return GetHomeResponse(id: json['id']);
  }

  const GetHomeResponse({required this.id});
  final int id;

  Map<String, dynamic> toJson() => {'id': id};

  @override
  List<Object?> get props => [id];
}
