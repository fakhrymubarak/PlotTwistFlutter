import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/auth/domain/repositories/auth_repository.dart';
import 'package:plot_twist/features/discovery/data/datasources/movie_local_data_source.dart';
import 'package:plot_twist/features/discovery/data/datasources/movie_remote_data_source.dart';
import 'package:plot_twist/features/discovery/data/datasources/watchlist_local_data_source.dart';
import 'package:plot_twist/features/discovery/data/datasources/watchlist_remote_data_source.dart';
import 'package:plot_twist/features/discovery/data/models/genre_model.dart';
import 'package:plot_twist/features/discovery/data/models/movie_model.dart';
import 'package:plot_twist/features/discovery/data/models/watchlist_sync_entry.dart';
import 'package:plot_twist/features/discovery/data/repositories/movie_repository_impl.dart';
import 'package:plot_twist/features/discovery/domain/entities/genre.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';

class MockMovieRemoteDataSource extends Mock implements MovieRemoteDataSource {}

class MockMovieLocalDataSource extends Mock implements MovieLocalDataSource {}

class MockWatchlistRemoteDataSource extends Mock
    implements WatchlistRemoteDataSource {}

class MockWatchlistLocalDataSource extends Mock
    implements WatchlistLocalDataSource {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockMovieRemoteDataSource remoteDataSource;
  late MockMovieLocalDataSource localDataSource;
  late MockWatchlistRemoteDataSource watchlistRemoteDataSource;
  late MockWatchlistLocalDataSource watchlistLocalDataSource;
  late MockAuthRepository authRepository;
  late MovieRepositoryImpl repository;

  setUpAll(() {
    dotenv.testLoad(fileInput: 'TMDB_GENRE_CACHE_DAYS=7');
    registerFallbackValue(
      const MovieModel(
        id: 0,
        title: 'Fallback',
        posterPath: null,
        overview: '',
      ),
    );
    registerFallbackValue(<GenreModel>[]);
    registerFallbackValue(WatchlistSyncAction.add);
  });

  setUp(() {
    remoteDataSource = MockMovieRemoteDataSource();
    localDataSource = MockMovieLocalDataSource();
    watchlistRemoteDataSource = MockWatchlistRemoteDataSource();
    watchlistLocalDataSource = MockWatchlistLocalDataSource();
    authRepository = MockAuthRepository();
    repository = MovieRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      watchlistRemoteDataSource: watchlistRemoteDataSource,
      watchlistLocalDataSource: watchlistLocalDataSource,
      authRepository: authRepository,
    );

    when(() => authRepository.getAccountId()).thenAnswer((_) async => 123);
    when(
      () => authRepository.getSessionId(),
    ).thenAnswer((_) async => 'session');
    when(
      () => watchlistRemoteDataSource.updateWatchlist(
        accountId: any(named: 'accountId'),
        sessionId: any(named: 'sessionId'),
        movieId: any(named: 'movieId'),
        shouldWatchlist: any(named: 'shouldWatchlist'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => watchlistLocalDataSource.upsertPendingAction(
        movieId: any(named: 'movieId'),
        action: any(named: 'action'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => watchlistLocalDataSource.fetchPendingActions(),
    ).thenAnswer((_) async => []);
    when(
      () => watchlistLocalDataSource.fetchPendingRemovalIds(),
    ).thenAnswer((_) async => <int>{});
  });

  test('filters out seen movies from remote results', () async {
    when(
      () => localDataSource.fetchSeenMovieIds(),
    ).thenAnswer((_) async => {1, 2});
    when(() => remoteDataSource.discoverMovies(page: 1)).thenAnswer(
      (_) async => [
        const MovieModel(
          id: 1,
          title: 'Seen',
          posterPath: '/seen.jpg',
          overview: '',
        ),
        const MovieModel(
          id: 3,
          title: 'Unseen',
          posterPath: '/unseen.jpg',
          overview: '',
        ),
      ],
    );

    final result = await repository.getUnseenMovies(page: 1);

    expect(result.page, 1);
    expect(result.movies.map((movie) => movie.id), [3]);
  });

  test('moves to next page when all remote movies are seen', () async {
    when(
      () => localDataSource.fetchSeenMovieIds(),
    ).thenAnswer((_) async => {1});
    when(() => remoteDataSource.discoverMovies(page: 1)).thenAnswer(
      (_) async => [
        const MovieModel(
          id: 1,
          title: 'Seen',
          posterPath: '/seen.jpg',
          overview: '',
        ),
      ],
    );
    when(() => remoteDataSource.discoverMovies(page: 2)).thenAnswer(
      (_) async => [
        const MovieModel(
          id: 4,
          title: 'Next',
          posterPath: '/next.jpg',
          overview: '',
        ),
      ],
    );

    final result = await repository.getUnseenMovies(page: 1);

    expect(result.page, 2);
    expect(result.movies.map((movie) => movie.id), [4]);
    verify(() => remoteDataSource.discoverMovies(page: 1)).called(1);
    verify(() => remoteDataSource.discoverMovies(page: 2)).called(1);
  });

  test('returns saved movies from local data source', () async {
    when(
      () => localDataSource.fetchSavedMovies(sortByCustomOrder: true),
    ).thenAnswer(
      (_) async => [
        const MovieModel(
          id: 7,
          title: 'Saved',
          posterPath: '/saved.jpg',
          overview: '',
        ),
      ],
    );

    final result = await repository.getSavedMovies(useCustomOrder: true);

    expect(result, isA<List<Movie>>());
    expect(result.map((movie) => movie.id), [7]);
    verify(
      () => localDataSource.fetchSavedMovies(sortByCustomOrder: true),
    ).called(1);
  });

  test('returns watched movies from local data source', () async {
    when(
      () => localDataSource.fetchWatchedMovies(sortByCustomOrder: true),
    ).thenAnswer(
      (_) async => [
        const MovieModel(
          id: 9,
          title: 'Watched',
          posterPath: '/watched.jpg',
          overview: '',
        ),
      ],
    );

    final result = await repository.getWatchedMovies(useCustomOrder: true);

    expect(result, isA<List<Movie>>());
    expect(result.map((movie) => movie.id), [9]);
    verify(
      () => localDataSource.fetchWatchedMovies(sortByCustomOrder: true),
    ).called(1);
  });

  test('delegates save movie to local data source', () async {
    const movie = Movie(
      id: 8,
      title: 'Save',
      posterPath: '/save.jpg',
      overview: '',
    );
    when(() => localDataSource.saveMovie(any())).thenAnswer((_) async {});

    await repository.saveMovie(movie: movie);

    verify(
      () => localDataSource.saveMovie(MovieModel.fromEntity(movie)),
    ).called(1);
  });

  test('delegates discard movie to local data source', () async {
    const movie = Movie(
      id: 10,
      title: 'Discard',
      posterPath: '/discard.jpg',
      overview: '',
    );
    when(() => localDataSource.discardMovie(any())).thenAnswer((_) async {});

    await repository.discardMovie(movie: movie);

    verify(
      () => localDataSource.discardMovie(MovieModel.fromEntity(movie)),
    ).called(1);
  });

  test('delegates move to watched', () async {
    const movie = Movie(
      id: 11,
      title: 'Watched',
      posterPath: '/watched.jpg',
      overview: '',
    );
    when(
      () => localDataSource.moveSavedToWatched(any()),
    ).thenAnswer((_) async {});

    await repository.markMovieAsWatched(movie: movie);

    verify(
      () => localDataSource.moveSavedToWatched(MovieModel.fromEntity(movie)),
    ).called(1);
  });

  test('delegates move back to saved', () async {
    const movie = Movie(
      id: 12,
      title: 'Saved',
      posterPath: '/saved.jpg',
      overview: '',
    );
    when(
      () => localDataSource.moveWatchedToSaved(any()),
    ).thenAnswer((_) async {});

    await repository.markMovieAsSaved(movie: movie);

    verify(
      () => localDataSource.moveWatchedToSaved(MovieModel.fromEntity(movie)),
    ).called(1);
  });

  test('delegates delete saved movie', () async {
    when(
      () => localDataSource.deleteSavedMovieById(3),
    ).thenAnswer((_) async {});

    await repository.deleteSavedMovie(id: 3);

    verify(() => localDataSource.deleteSavedMovieById(3)).called(1);
  });

  test('delegates reorder saved movies', () async {
    when(
      () => localDataSource.updateSavedOrder([1, 2]),
    ).thenAnswer((_) async {});

    await repository.reorderSavedMovies(orderedIds: [1, 2]);

    verify(() => localDataSource.updateSavedOrder([1, 2])).called(1);
  });

  test('delegates reorder watched movies', () async {
    when(
      () => localDataSource.updateWatchedOrder([2, 1]),
    ).thenAnswer((_) async {});

    await repository.reorderWatchedMovies(orderedIds: [2, 1]);

    verify(() => localDataSource.updateWatchedOrder([2, 1])).called(1);
  });

  test('returns cached genres when cache is fresh', () async {
    final now = DateTime.now().millisecondsSinceEpoch;
    const cached = [GenreModel(id: 28, name: 'Action')];
    when(
      () => localDataSource.fetchGenresUpdatedAt(),
    ).thenAnswer((_) async => now);
    when(() => localDataSource.fetchGenres()).thenAnswer((_) async => cached);

    final result = await repository.getGenres();

    expect(result, isA<List<Genre>>());
    expect(result.map((genre) => genre.id), [28]);
    verify(() => localDataSource.fetchGenres()).called(1);
    verifyNever(() => remoteDataSource.fetchGenres());
  });

  test('fetches remote genres when cache is stale', () async {
    final stale = DateTime.now()
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch;
    const remoteGenres = [GenreModel(id: 12, name: 'Adventure')];
    when(
      () => localDataSource.fetchGenresUpdatedAt(),
    ).thenAnswer((_) async => stale);
    when(
      () => remoteDataSource.fetchGenres(),
    ).thenAnswer((_) async => remoteGenres);
    when(
      () => localDataSource.upsertGenres(
        genres: any(named: 'genres'),
        updatedAt: any(named: 'updatedAt'),
      ),
    ).thenAnswer((_) async {});

    final result = await repository.getGenres();

    expect(result, remoteGenres);
    verify(() => remoteDataSource.fetchGenres()).called(1);
    verify(
      () => localDataSource.upsertGenres(
        genres: any(named: 'genres'),
        updatedAt: any(named: 'updatedAt'),
      ),
    ).called(1);
  });

  test('syncWatchlistOnAppStart returns early without session', () async {
    when(() => authRepository.getAccountId()).thenAnswer((_) async => null);

    await repository.syncWatchlistOnAppStart();

    verifyNever(
      () => watchlistRemoteDataSource.fetchWatchlistMovies(
        accountId: any(named: 'accountId'),
        sessionId: any(named: 'sessionId'),
      ),
    );
    verifyNever(() => watchlistLocalDataSource.fetchPendingActions());
  });

  test('syncWatchlistOnAppStart merges remote watchlist into saved', () async {
    when(
      () => watchlistRemoteDataSource.fetchWatchlistMovies(
        accountId: any(named: 'accountId'),
        sessionId: any(named: 'sessionId'),
      ),
    ).thenAnswer(
      (_) async => const [
        MovieModel(id: 1, title: 'Remote', posterPath: null, overview: ''),
        MovieModel(id: 2, title: 'Skip', posterPath: null, overview: ''),
      ],
    );
    when(
      () => watchlistLocalDataSource.fetchPendingRemovalIds(),
    ).thenAnswer((_) async => {2});
    when(
      () => localDataSource.fetchSeenMovieIds(),
    ).thenAnswer((_) async => <int>{});
    when(
      () => localDataSource.saveMovieIfMissing(any()),
    ).thenAnswer((_) async {});

    await repository.syncWatchlistOnAppStart();

    verify(
      () => localDataSource.saveMovieIfMissing(
        const MovieModel(
          id: 1,
          title: 'Remote',
          posterPath: null,
          overview: '',
        ),
      ),
    ).called(1);
    verifyNever(
      () => localDataSource.saveMovieIfMissing(
        const MovieModel(id: 2, title: 'Skip', posterPath: null, overview: ''),
      ),
    );
  });
}
