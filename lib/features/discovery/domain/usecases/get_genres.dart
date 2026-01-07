import '../entities/genre.dart';
import '../repositories/movie_repository.dart';

class GetGenres {
  const GetGenres(this.repository);

  final MovieRepository repository;

  Future<List<Genre>> call() {
    return repository.getGenres();
  }
}
