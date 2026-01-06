import '../../domain/entities/movie.dart';
import '../../domain/entities/unseen_movies_page.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_local_data_source.dart';
import '../datasources/movie_remote_data_source.dart';

class MovieRepositoryImpl implements MovieRepository {
  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

  @override
  Future<UnseenMoviesPage> getUnseenMovies({required int page}) {
    throw UnimplementedError();
  }

  @override
  Future<List<Movie>> getSavedMovies() {
    throw UnimplementedError();
  }

  @override
  Future<void> saveMovieInteraction({
    required Movie movie,
    required MovieStatus status,
  }) {
    throw UnimplementedError();
  }
}
