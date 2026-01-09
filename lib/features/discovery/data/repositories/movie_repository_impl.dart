import '../../../../core/config/tmdb_config.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/unseen_movies_page.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_local_data_source.dart';
import '../datasources/movie_remote_data_source.dart';
import '../datasources/watchlist_local_data_source.dart';
import '../datasources/watchlist_remote_data_source.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../models/watchlist_sync_entry.dart';

class MovieRepositoryImpl implements MovieRepository {
  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.watchlistRemoteDataSource,
    required this.watchlistLocalDataSource,
    required this.authRepository,
  });

  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;
  final WatchlistRemoteDataSource watchlistRemoteDataSource;
  final WatchlistLocalDataSource watchlistLocalDataSource;
  final AuthRepository authRepository;

  @override
  Future<UnseenMoviesPage> getUnseenMovies({required int page}) async {
    final seenIds = await localDataSource.fetchSeenMovieIds();
    var currentPage = page;

    while (true) {
      final remoteMovies = await remoteDataSource.discoverMovies(
        page: currentPage,
      );
      if (remoteMovies.isEmpty) {
        return UnseenMoviesPage(page: currentPage, movies: const []);
      }

      final unseenMovies = remoteMovies
          .where((movie) => !seenIds.contains(movie.id))
          .map<Movie>((movie) => movie)
          .toList();

      if (unseenMovies.isNotEmpty) {
        return UnseenMoviesPage(page: currentPage, movies: unseenMovies);
      }

      currentPage += 1;
    }
  }

  @override
  Future<List<Movie>> getSavedMovies({required bool useCustomOrder}) async {
    final saved = await localDataSource.fetchSavedMovies(
      sortByCustomOrder: useCustomOrder,
    );
    return saved.map<Movie>((movie) => movie).toList();
  }

  @override
  Future<List<Movie>> getWatchedMovies({required bool useCustomOrder}) async {
    final watched = await localDataSource.fetchWatchedMovies(
      sortByCustomOrder: useCustomOrder,
    );
    return watched.map<Movie>((movie) => movie).toList();
  }

  @override
  Future<void> saveMovie({required Movie movie}) async {
    await localDataSource.saveMovie(MovieModel.fromEntity(movie));
    await _syncWatchlistMutation(
      movieId: movie.id,
      action: WatchlistSyncAction.add,
    );
  }

  @override
  Future<void> discardMovie({required Movie movie}) {
    return localDataSource.discardMovie(MovieModel.fromEntity(movie));
  }

  @override
  Future<void> markMovieAsWatched({required Movie movie}) async {
    await localDataSource.moveSavedToWatched(MovieModel.fromEntity(movie));
    await _syncWatchlistMutation(
      movieId: movie.id,
      action: WatchlistSyncAction.remove,
    );
  }

  @override
  Future<void> markMovieAsSaved({required Movie movie}) async {
    await localDataSource.moveWatchedToSaved(MovieModel.fromEntity(movie));
    await _syncWatchlistMutation(
      movieId: movie.id,
      action: WatchlistSyncAction.add,
    );
  }

  @override
  Future<void> deleteSavedMovie({required int id}) async {
    await localDataSource.deleteSavedMovieById(id);
    await _syncWatchlistMutation(
      movieId: id,
      action: WatchlistSyncAction.remove,
    );
  }

  @override
  Future<void> reorderSavedMovies({required List<int> orderedIds}) {
    return localDataSource.updateSavedOrder(orderedIds);
  }

  @override
  Future<void> reorderWatchedMovies({required List<int> orderedIds}) {
    return localDataSource.updateWatchedOrder(orderedIds);
  }

  @override
  Future<List<Genre>> getGenres() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final cacheDays = TmdbConfig.genreCacheDays;
    final cacheWindowMs = Duration(days: cacheDays).inMilliseconds;
    if (cacheWindowMs > 0) {
      final updatedAt = await localDataSource.fetchGenresUpdatedAt();
      if (updatedAt != null && now - updatedAt <= cacheWindowMs) {
        final cached = await localDataSource.fetchGenres();
        if (cached.isNotEmpty) {
          return cached;
        }
      }
    }

    final genres = await remoteDataSource.fetchGenres();
    await localDataSource.upsertGenres(
      genres: genres.map(_asGenreModel).toList(),
      updatedAt: now,
    );
    return genres;
  }

  @override
  Future<void> syncWatchlistOnAppStart() async {
    final context = await _getAccountContext();
    if (context == null) {
      return;
    }

    await _flushWatchlistQueue(
      accountId: context.accountId,
      sessionId: context.sessionId,
    );

    List<MovieModel> remoteMovies;
    try {
      remoteMovies = await watchlistRemoteDataSource.fetchWatchlistMovies(
        accountId: context.accountId,
        sessionId: context.sessionId,
      );
    } catch (_) {
      return;
    }

    final pendingRemovals = await watchlistLocalDataSource
        .fetchPendingRemovalIds();
    final seenIds = await localDataSource.fetchSeenMovieIds();

    for (final movie in remoteMovies) {
      if (pendingRemovals.contains(movie.id)) {
        continue;
      }
      if (seenIds.contains(movie.id)) {
        continue;
      }
      await localDataSource.saveMovieIfMissing(movie);
    }
  }

  GenreModel _asGenreModel(Genre genre) {
    if (genre is GenreModel) {
      return genre;
    }
    return GenreModel(id: genre.id, name: genre.name);
  }

  Future<void> _syncWatchlistMutation({
    required int movieId,
    required WatchlistSyncAction action,
  }) async {
    final context = await _getAccountContext();
    if (context == null) {
      await watchlistLocalDataSource.upsertPendingAction(
        movieId: movieId,
        action: action,
      );
      return;
    }

    try {
      await watchlistRemoteDataSource.updateWatchlist(
        accountId: context.accountId,
        sessionId: context.sessionId,
        movieId: movieId,
        shouldWatchlist: action == WatchlistSyncAction.add,
      );
    } catch (_) {
      await watchlistLocalDataSource.upsertPendingAction(
        movieId: movieId,
        action: action,
      );
    }
  }

  Future<void> _flushWatchlistQueue({
    required int accountId,
    required String sessionId,
  }) async {
    final pending = await watchlistLocalDataSource.fetchPendingActions();
    for (final entry in pending) {
      try {
        await watchlistRemoteDataSource.updateWatchlist(
          accountId: accountId,
          sessionId: sessionId,
          movieId: entry.movieId,
          shouldWatchlist: entry.action == WatchlistSyncAction.add,
        );
        await watchlistLocalDataSource.deletePendingAction(entry.movieId);
      } catch (_) {
        // Keep the entry queued for next app start.
      }
    }
  }

  Future<_AccountContext?> _getAccountContext() async {
    final accountId = await authRepository.getAccountId();
    final sessionId = await authRepository.getSessionId();
    if (accountId == null || sessionId == null || sessionId.isEmpty) {
      return null;
    }
    return _AccountContext(accountId: accountId, sessionId: sessionId);
  }
}

class _AccountContext {
  const _AccountContext({required this.accountId, required this.sessionId});

  final int accountId;
  final String sessionId;
}
