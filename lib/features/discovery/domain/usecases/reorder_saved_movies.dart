import '../repositories/movie_repository.dart';

class ReorderSavedMovies {
  const ReorderSavedMovies(this.repository);

  final MovieRepository repository;

  Future<void> call({required List<int> orderedIds}) {
    return repository.reorderSavedMovies(orderedIds: orderedIds);
  }
}
