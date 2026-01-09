import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class GetWatchedMovies {
  const GetWatchedMovies(this.repository);

  final MovieRepository repository;

  Future<List<Movie>> call({bool useCustomOrder = true}) {
    return repository.getWatchedMovies(useCustomOrder: useCustomOrder);
  }
}
