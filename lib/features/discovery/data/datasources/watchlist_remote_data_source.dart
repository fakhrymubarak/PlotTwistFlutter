import '../models/movie_model.dart';

abstract class WatchlistRemoteDataSource {
  Future<List<MovieModel>> fetchWatchlistMovies({
    required int accountId,
    required String sessionId,
  });

  Future<void> updateWatchlist({
    required int accountId,
    required String sessionId,
    required int movieId,
    required bool shouldWatchlist,
  });
}
