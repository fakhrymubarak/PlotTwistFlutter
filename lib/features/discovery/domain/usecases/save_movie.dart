import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class SaveMovie {
  const SaveMovie(this.repository);

  final MovieRepository repository;

  Future<void> call({required Movie movie}) {
    return repository.saveMovie(movie: movie);
  }
}
