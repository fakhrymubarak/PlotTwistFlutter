import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_watched_movies.dart';
import 'package:plot_twist/features/discovery/domain/usecases/mark_movie_as_saved.dart';
import 'package:plot_twist/features/discovery/domain/usecases/reorder_watched_movies.dart';
import 'package:plot_twist/features/watched/presentation/bloc/watched_movies_bloc.dart';
import 'package:plot_twist/features/watched/presentation/bloc/watched_movies_event.dart';
import 'package:plot_twist/features/watched/presentation/bloc/watched_movies_state.dart';

class MockGetWatchedMovies extends Mock implements GetWatchedMovies {}

class MockMarkMovieAsSaved extends Mock implements MarkMovieAsSaved {}

class MockReorderWatchedMovies extends Mock implements ReorderWatchedMovies {}

void main() {
  late MockGetWatchedMovies getWatchedMovies;
  late MockMarkMovieAsSaved markMovieAsSaved;
  late MockReorderWatchedMovies reorderWatchedMovies;
  late WatchedMoviesBloc bloc;

  const movie = Movie(
    id: 21,
    title: 'Watched',
    posterPath: '/watched.jpg',
    overview: '',
  );
  const movieTwo = Movie(
    id: 22,
    title: 'Second',
    posterPath: '/second.jpg',
    overview: '',
  );

  setUp(() {
    getWatchedMovies = MockGetWatchedMovies();
    markMovieAsSaved = MockMarkMovieAsSaved();
    reorderWatchedMovies = MockReorderWatchedMovies();
    bloc = WatchedMoviesBloc(
      getWatchedMovies: getWatchedMovies,
      markMovieAsSaved: markMovieAsSaved,
      reorderWatchedMovies: reorderWatchedMovies,
    );
  });

  blocTest<WatchedMoviesBloc, WatchedMoviesState>(
    'emits loaded when watched movies exist',
    build: () {
      when(
        () => getWatchedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => [movie]);
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadWatchedMoviesRequested()),
    expect: () => [
      const WatchedMoviesLoading(),
      const WatchedMoviesLoaded(movies: [movie]),
    ],
  );

  blocTest<WatchedMoviesBloc, WatchedMoviesState>(
    'emits empty when no watched movies exist',
    build: () {
      when(
        () => getWatchedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => []);
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadWatchedMoviesRequested()),
    expect: () => [const WatchedMoviesLoading(), const WatchedMoviesEmpty()],
  );

  blocTest<WatchedMoviesBloc, WatchedMoviesState>(
    'emits error when loading fails',
    build: () {
      when(
        () => getWatchedMovies(useCustomOrder: true),
      ).thenThrow(Exception('db error'));
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadWatchedMoviesRequested()),
    expect: () => [
      const WatchedMoviesLoading(),
      const WatchedMoviesError('Exception: db error'),
    ],
  );

  blocTest<WatchedMoviesBloc, WatchedMoviesState>(
    'moves movie back to saved list',
    build: () {
      when(() => markMovieAsSaved(movie: movie)).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const WatchedMoviesLoaded(movies: [movie]),
    act: (bloc) => bloc.add(const MarkMovieAsSavedRequested(movie: movie)),
    expect: () => [
      const WatchedMoviesEmpty(),
      const WatchedMoviesNotice(movies: [], message: 'Moved back to saved.'),
    ],
    verify: (_) {
      verify(() => markMovieAsSaved(movie: movie)).called(1);
    },
  );

  blocTest<WatchedMoviesBloc, WatchedMoviesState>(
    'restores list when unwatch fails',
    build: () {
      when(
        () => markMovieAsSaved(movie: movie),
      ).thenThrow(Exception('db error'));
      when(
        () => getWatchedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => [movie]);
      return bloc;
    },
    seed: () => const WatchedMoviesLoaded(movies: [movie]),
    act: (bloc) => bloc.add(const MarkMovieAsSavedRequested(movie: movie)),
    expect: () => [
      const WatchedMoviesEmpty(),
      const WatchedMoviesNotice(
        movies: [movie],
        message: 'Failed to move back to saved.',
      ),
    ],
    verify: (_) {
      verify(() => markMovieAsSaved(movie: movie)).called(1);
      verify(() => getWatchedMovies(useCustomOrder: true)).called(1);
    },
  );

  blocTest<WatchedMoviesBloc, WatchedMoviesState>(
    'reorders movies and persists order',
    build: () {
      when(
        () => reorderWatchedMovies(orderedIds: [22, 21]),
      ).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const WatchedMoviesLoaded(movies: [movie, movieTwo]),
    act: (bloc) => bloc.add(
      const ReorderWatchedMoviesRequested(movies: [movieTwo, movie]),
    ),
    expect: () => [
      const WatchedMoviesLoaded(movies: [movieTwo, movie]),
    ],
    verify: (_) {
      verify(() => reorderWatchedMovies(orderedIds: [22, 21])).called(1);
    },
  );

  blocTest<WatchedMoviesBloc, WatchedMoviesState>(
    'restores list when reorder fails',
    build: () {
      when(
        () => reorderWatchedMovies(orderedIds: [22, 21]),
      ).thenThrow(Exception('db error'));
      when(
        () => getWatchedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => [movie, movieTwo]);
      return bloc;
    },
    seed: () => const WatchedMoviesLoaded(movies: [movie, movieTwo]),
    act: (bloc) => bloc.add(
      const ReorderWatchedMoviesRequested(movies: [movieTwo, movie]),
    ),
    expect: () => [
      const WatchedMoviesLoaded(movies: [movieTwo, movie]),
      const WatchedMoviesNotice(
        movies: [movie, movieTwo],
        message: 'Failed to save order.',
      ),
    ],
    verify: (_) {
      verify(() => reorderWatchedMovies(orderedIds: [22, 21])).called(1);
      verify(() => getWatchedMovies(useCustomOrder: true)).called(1);
    },
  );
}
