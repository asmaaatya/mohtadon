// GENERATED FILE - DO NOT EDIT

import '../../splash.dart';

class SplashRepository extends BaseSplashRepository {
  final BaseSplashRemoteDataSource baseSplashRemoteDataSource;

  SplashRepository(this.baseSplashRemoteDataSource);

  @override
  Future<Result<GetSplashResponse>> getSplash(params) async {
    return await baseSplashRemoteDataSource.getSplash(params);
  }
}
