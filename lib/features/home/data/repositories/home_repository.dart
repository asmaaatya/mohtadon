// GENERATED FILE - DO NOT EDIT

import '../../home.dart';

class HomeRepository extends BaseHomeRepository {
  HomeRepository(this.baseHomeRemoteDataSource);
  final BaseHomeRemoteDataSource baseHomeRemoteDataSource;

  @override
  Future<Result<GetHomeResponse>> getHome(params) async {
    return await baseHomeRemoteDataSource.getHome(params);
  }
}
