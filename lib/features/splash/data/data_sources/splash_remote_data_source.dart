// GENERATED FILE - DO NOT EDIT

import '../../splash.dart';

abstract class BaseSplashRemoteDataSource {
  Future<Result<GetSplashResponse>> getSplash(GetSplashRequest params);
}

class SplashRemoteDataSource implements BaseSplashRemoteDataSource {
  @override
  Future<Result<GetSplashResponse>> getSplash(GetSplashRequest params) async {
    return await DioHelper.getData(
      endPoint: 'TODO_ADD_ENDPOINT',
      query: params.toJson(),
      fromJson: (data) {
        return GetSplashResponse.fromJson(data);
      },
    );
  }
}
