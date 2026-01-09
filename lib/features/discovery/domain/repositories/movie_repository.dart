import '../entities/movie.dart';
import '../entities/unseen_movies_page.dart';
import '../entities/genre.dart';

abstract class MovieRepository {
  Future<UnseenMoviesPage> getUnseenMovies({required int page});
  Future<void> saveMovie({required Movie movie});
  Future<void> discardMovie({required Movie movie});
  Future<void> markMovieAsWatched({required Movie movie});
  Future<void> markMovieAsSaved({required Movie movie});
  Future<List<Movie>> getSavedMovies({required bool useCustomOrder});
  Future<List<Movie>> getWatchedMovies({required bool useCustomOrder});
  Future<void> deleteSavedMovie({required int id});
  Future<void> reorderSavedMovies({required List<int> orderedIds});
  Future<void> reorderWatchedMovies({required List<int> orderedIds});
  Future<List<Genre>> getGenres();
  Future<void> syncWatchlistOnAppStart();
}
