import '../../domain/entities/movie.dart';
import '../models/movie_model.dart';

abstract class MovieLocalDataSource {
  Future<Set<int>> fetchSeenMovieIds();
  Future<void> saveMovieInteraction({
    required MovieModel movie,
    required MovieStatus status,
  });
  Future<List<MovieModel>> fetchSavedMovies();
  Future<List<MovieModel>> fetchWatchedMovies();
  Future<void> deleteMovieById(int id);
}
