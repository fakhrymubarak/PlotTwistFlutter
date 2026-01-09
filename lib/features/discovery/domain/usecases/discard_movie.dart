import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class DiscardMovie {
  const DiscardMovie(this.repository);

  final MovieRepository repository;

  Future<void> call({required Movie movie}) {
    return repository.discardMovie(movie: movie);
  }
}
