import '../../../../core/config/tmdb_config.dart';
import '../../domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/unseen_movies_page.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_local_data_source.dart';
import '../datasources/movie_remote_data_source.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';

class MovieRepositoryImpl implements MovieRepository {
  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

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
  Future<void> saveMovie({required Movie movie}) {
    return localDataSource.saveMovie(MovieModel.fromEntity(movie));
  }

  @override
  Future<void> discardMovie({required Movie movie}) {
    return localDataSource.discardMovie(MovieModel.fromEntity(movie));
  }

  @override
  Future<void> markMovieAsWatched({required Movie movie}) {
    return localDataSource.moveSavedToWatched(MovieModel.fromEntity(movie));
  }

  @override
  Future<void> markMovieAsSaved({required Movie movie}) {
    return localDataSource.moveWatchedToSaved(MovieModel.fromEntity(movie));
  }

  @override
  Future<void> deleteSavedMovie({required int id}) {
    return localDataSource.deleteSavedMovieById(id);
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

  GenreModel _asGenreModel(Genre genre) {
    if (genre is GenreModel) {
      return genre;
    }
    return GenreModel(id: genre.id, name: genre.name);
  }
}
