
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/Remote/api_constance.dart';
import '../../../../core/network/Remote/dio_helper.dart';
import '../../../../core/network/error_message_model.dart';
import '../../../../core/network/movies_list_with_pagination.dart';
import '../../domain/usecases/get_movie_details_usecase.dart';
import '../models/movie_model.dart';

abstract class BaseMovieRemoteDataSource {
  Future<MoviesListWithPaginationModel> getPopularMovies(parameters);

  Future<MovieModel> getMovieDetails(MovieDetailsParameters parameters);
}

class MovieRemoteDataSource extends BaseMovieRemoteDataSource {
  @override
  Future<MoviesListWithPaginationModel> getPopularMovies(parameters) async {
    final response = await DioHelper.getData(
      endPoint: ApiConstance.popularMoviesPath,
      query: {"page": parameters.page},
    );

    if (response.statusCode == 200) {
      return MoviesListWithPaginationModel.fromJson(response.data);
    } else {
      throw ServerException(
        errorMessageModel: ErrorMessageModel.fromJson(response.data),
      );
    }
  }

  @override
  Future<MovieModel> getMovieDetails(MovieDetailsParameters parameters) async {
    final response = await DioHelper.getData(
      endPoint: ApiConstance.movieDetailsPath(parameters.movieId),
    );

    if (response.statusCode == 200) {
      return MovieModel.fromJson(response.data);
    } else {
      throw ServerException(
        errorMessageModel: ErrorMessageModel.fromJson(response.data),
      );
    }
  }
}
