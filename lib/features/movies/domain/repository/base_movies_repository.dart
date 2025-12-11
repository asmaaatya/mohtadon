import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/network/movies_list_with_pagination.dart';
import '../entities/movie.dart';
import '../usecases/get_movie_details_usecase.dart';

abstract class BaseMoviesRepository {
  Future<Either<Failure, MoviesListWithPaginationEntity>> getPopularMovies(
    parameters,
  );

  Future<Either<Failure, Movie>> getMovieDetails(
    MovieDetailsParameters parameters,
  );
}
