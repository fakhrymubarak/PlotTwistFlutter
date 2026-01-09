import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class GetSavedMovies {
  const GetSavedMovies(this.repository);

  final MovieRepository repository;

  Future<List<Movie>> call({bool useCustomOrder = true}) {
    return repository.getSavedMovies(useCustomOrder: useCustomOrder);
  }
}
