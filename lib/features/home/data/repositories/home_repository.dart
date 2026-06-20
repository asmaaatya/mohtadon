// GENERATED FILE - DO NOT EDIT

import '../../home.dart';

class HomeRepository extends BaseHomeRepository {
  final BaseHomeRemoteDataSource baseHomeRemoteDataSource;

  HomeRepository(this.baseHomeRemoteDataSource);

  @override
  Future<Result<GetHomeResponse>> getHome(params) async {
    return await baseHomeRemoteDataSource.getHome(params);
  }
}
