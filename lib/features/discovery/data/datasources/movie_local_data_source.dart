import '../models/genre_model.dart';
import '../models/movie_model.dart';

abstract class MovieLocalDataSource {
  Future<Set<int>> fetchSeenMovieIds();
  Future<void> saveMovie(MovieModel movie);
  Future<void> saveMovieIfMissing(MovieModel movie);
  Future<void> discardMovie(MovieModel movie);
  Future<void> moveSavedToWatched(MovieModel movie);
  Future<void> moveWatchedToSaved(MovieModel movie);
  Future<List<MovieModel>> fetchSavedMovies({required bool sortByCustomOrder});
  Future<List<MovieModel>> fetchWatchedMovies({
    required bool sortByCustomOrder,
  });
  Future<void> deleteSavedMovieById(int id);
  Future<void> updateSavedOrder(List<int> orderedIds);
  Future<void> updateWatchedOrder(List<int> orderedIds);
  Future<List<GenreModel>> fetchGenres();
  Future<int?> fetchGenresUpdatedAt();
  Future<void> upsertGenres({
    required List<GenreModel> genres,
    required int updatedAt,
  });
}
