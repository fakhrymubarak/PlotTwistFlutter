import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class MarkMovieAsWatched {
  const MarkMovieAsWatched(this.repository);

  final MovieRepository repository;

  Future<void> call({required Movie movie}) {
    return repository.markMovieAsWatched(movie: movie);
  }
}
