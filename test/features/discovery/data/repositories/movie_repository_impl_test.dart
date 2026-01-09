import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/data/datasources/movie_local_data_source.dart';
import 'package:plot_twist/features/discovery/data/datasources/movie_remote_data_source.dart';
import 'package:plot_twist/features/discovery/data/models/movie_model.dart';
import 'package:plot_twist/features/discovery/data/repositories/movie_repository_impl.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';

class MockMovieRemoteDataSource extends Mock implements MovieRemoteDataSource {}

class MockMovieLocalDataSource extends Mock implements MovieLocalDataSource {}

void main() {
  late MockMovieRemoteDataSource remoteDataSource;
  late MockMovieLocalDataSource localDataSource;
  late MovieRepositoryImpl repository;

  setUp(() {
    remoteDataSource = MockMovieRemoteDataSource();
    localDataSource = MockMovieLocalDataSource();
    repository = MovieRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );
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
    when(() => localDataSource.fetchSavedMovies()).thenAnswer(
      (_) async => [
        const MovieModel(
          id: 7,
          title: 'Saved',
          posterPath: '/saved.jpg',
          overview: '',
        ),
      ],
    );

    final result = await repository.getSavedMovies();

    expect(result, isA<List<Movie>>());
    expect(result.map((movie) => movie.id), [7]);
    verify(() => localDataSource.fetchSavedMovies()).called(1);
  });

  test('returns watched movies from local data source', () async {
    when(() => localDataSource.fetchWatchedMovies()).thenAnswer(
      (_) async => [
        const MovieModel(
          id: 9,
          title: 'Watched',
          posterPath: '/watched.jpg',
          overview: '',
        ),
      ],
    );

    final result = await repository.getWatchedMovies();

    expect(result, isA<List<Movie>>());
    expect(result.map((movie) => movie.id), [9]);
    verify(() => localDataSource.fetchWatchedMovies()).called(1);
  });
}
