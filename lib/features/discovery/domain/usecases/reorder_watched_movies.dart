import '../repositories/movie_repository.dart';

class ReorderWatchedMovies {
  const ReorderWatchedMovies(this.repository);

  final MovieRepository repository;

  Future<void> call({required List<int> orderedIds}) {
    return repository.reorderWatchedMovies(orderedIds: orderedIds);
  }
}
