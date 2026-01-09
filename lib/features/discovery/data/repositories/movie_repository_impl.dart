import '../../domain/entities/movie.dart';
import '../../domain/entities/genre.dart';
import '../../domain/entities/unseen_movies_page.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_local_data_source.dart';
import '../datasources/movie_remote_data_source.dart';
import '../models/movie_model.dart';

class MovieRepositoryImpl implements MovieRepository {
  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;
  List<Genre>? _cachedGenres;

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
  Future<List<Movie>> getSavedMovies() async {
    final saved = await localDataSource.fetchSavedMovies();
    return saved.map<Movie>((movie) => movie).toList();
  }

  @override
  Future<List<Movie>> getWatchedMovies() async {
    final watched = await localDataSource.fetchWatchedMovies();
    return watched.map<Movie>((movie) => movie).toList();
  }

  @override
  Future<void> saveMovieInteraction({
    required Movie movie,
    required MovieStatus status,
  }) {
    return localDataSource.saveMovieInteraction(
      movie: MovieModel.fromEntity(movie),
      status: status,
    );
  }

  @override
  Future<void> deleteSavedMovie({required int id}) {
    return localDataSource.deleteMovieById(id);
  }

  @override
  Future<List<Genre>> getGenres() async {
    final cached = _cachedGenres;
    if (cached != null) {
      return cached;
    }
    final genres = await remoteDataSource.fetchGenres();
    _cachedGenres = genres;
    return genres;
  }
}
