import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class SaveMovieInteraction {
  const SaveMovieInteraction(this.repository);

  final MovieRepository repository;

  Future<void> call({required Movie movie, required MovieStatus status}) {
    return repository.saveMovieInteraction(movie: movie, status: status);
  }
}
