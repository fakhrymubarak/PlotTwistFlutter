import '../entities/unseen_movies_page.dart';
import '../repositories/movie_repository.dart';

class GetUnseenMovies {
  const GetUnseenMovies(this.repository);

  final MovieRepository repository;

  Future<UnseenMoviesPage> call({required int page}) {
    return repository.getUnseenMovies(page: page);
  }
}
