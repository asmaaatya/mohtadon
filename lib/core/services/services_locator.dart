import 'package:get_it/get_it.dart';
import '../../features/movies/data/datasource/movie_remote_data_source.dart';
import '../../features/movies/data/repository/movies_repository.dart';
import '../../features/movies/domain/repository/base_movies_repository.dart';
import '../../features/movies/domain/usecases/get_movie_details_usecase.dart';
import '../../features/movies/domain/usecases/get_popular_movies_usecase.dart';
import '../../features/movies/presentation/controller/movie_details/movie_details_cubit.dart';

import '../../features/movies/presentation/controller/movies/movies_cubit.dart';
final sl = GetIt.instance;

class ServicesLocator {
  void init() {
    ///Movies

    /// Bloc
    sl.registerFactory(() => MoviesCubit(sl()));
    sl.registerFactory(() => MovieDetailsCubit(sl()));

    /// Use Cases
    sl.registerLazySingleton(() => GetPopularMoviesUseCase(sl()));
    sl.registerLazySingleton(() => GetMovieDetailsUseCase(sl()));

    /// Repository
    sl.registerLazySingleton<BaseMoviesRepository>(
      () => MoviesRepository(sl()),
    );

    /// DATA SOURCE
    sl.registerLazySingleton<BaseMovieRemoteDataSource>(
      () => MovieRemoteDataSource(),
    );

  }
}
