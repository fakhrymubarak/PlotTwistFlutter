import '../entities/movie.dart';
import '../entities/unseen_movies_page.dart';
import '../entities/genre.dart';

abstract class MovieRepository {
  Future<UnseenMoviesPage> getUnseenMovies({required int page});
  Future<void> saveMovieInteraction({
    required Movie movie,
    required MovieStatus status,
  });
  Future<List<Movie>> getSavedMovies();
  Future<List<Movie>> getWatchedMovies();
  Future<void> deleteSavedMovie({required int id});
  Future<List<Genre>> getGenres();
}
