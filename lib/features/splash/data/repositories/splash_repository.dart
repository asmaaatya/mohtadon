// GENERATED FILE - DO NOT EDIT

import '../../splash.dart';

class SplashRepository extends BaseSplashRepository {

  SplashRepository(this.baseSplashRemoteDataSource);
  final BaseSplashRemoteDataSource baseSplashRemoteDataSource;

  @override
  Future<Result<GetSplashResponse>> getSplash(params) async {
    return await baseSplashRemoteDataSource.getSplash(params);
  }
}
