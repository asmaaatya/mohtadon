// GENERATED FILE - DO NOT EDIT

import 'package:equatable/equatable.dart';
import '../../home.dart';

class GetHomeUseCase extends BaseUseCase<GetHomeResponse, GetHomeRequest> {
  final BaseHomeRepository repository;

  GetHomeUseCase(this.repository);

  @override
  Future<Result<GetHomeResponse>> call(GetHomeRequest params) async {
    return await repository.getHome(params);
  }
}

class GetHomeRequest extends Equatable {
  final int id;

  const GetHomeRequest({required this.id});

  Map<String, dynamic> toJson() => {'id': id};

  @override
  List<Object?> get props => [id];
}

class GetHomeResponse extends Equatable {
  final int id;

  const GetHomeResponse({required this.id});

  Map<String, dynamic> toJson() => {'id': id};

  factory GetHomeResponse.fromJson(Map<String, dynamic> json) {
    return GetHomeResponse(id: json['id']);
  }

  @override
  List<Object?> get props => [id];
}
