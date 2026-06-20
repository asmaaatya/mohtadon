// GENERATED FILE - DO NOT EDIT

import '../../home.dart';

abstract class BaseHomeRemoteDataSource {
  Future<Result<GetHomeResponse>> getHome(GetHomeRequest params);
}

class HomeRemoteDataSource implements BaseHomeRemoteDataSource {
  @override
  Future<Result<GetHomeResponse>> getHome(GetHomeRequest params) async {
    return await DioHelper.getData(
      endPoint: 'TODO_ADD_ENDPOINT',
      query: params.toJson(),
      fromJson: (data) {
        return GetHomeResponse.fromJson(data);
      },
    );
  }
}
