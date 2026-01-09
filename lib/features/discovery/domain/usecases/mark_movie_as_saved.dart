import '../entities/movie.dart';
import '../repositories/movie_repository.dart';

class MarkMovieAsSaved {
  const MarkMovieAsSaved(this.repository);

  final MovieRepository repository;

  Future<void> call({required Movie movie}) {
    return repository.saveMovieInteraction(
      movie: movie,
      status: MovieStatus.saved,
    );
  }
}
