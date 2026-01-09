import '../repositories/movie_repository.dart';

class SyncWatchlistOnAppStart {
  const SyncWatchlistOnAppStart(this.repository);

  final MovieRepository repository;

  Future<void> call() {
    return repository.syncWatchlistOnAppStart();
  }
}
