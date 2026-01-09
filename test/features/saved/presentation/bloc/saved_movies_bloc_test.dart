import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/usecases/delete_saved_movie.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_saved_movies.dart';
import 'package:plot_twist/features/discovery/domain/usecases/mark_movie_as_watched.dart';
import 'package:plot_twist/features/discovery/domain/usecases/reorder_saved_movies.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_bloc.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_event.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_state.dart';

class MockGetSavedMovies extends Mock implements GetSavedMovies {}

class MockDeleteSavedMovie extends Mock implements DeleteSavedMovie {}

class MockMarkMovieAsWatched extends Mock implements MarkMovieAsWatched {}

class MockReorderSavedMovies extends Mock implements ReorderSavedMovies {}

void main() {
  late MockGetSavedMovies getSavedMovies;
  late MockDeleteSavedMovie deleteSavedMovie;
  late MockMarkMovieAsWatched markMovieAsWatched;
  late MockReorderSavedMovies reorderSavedMovies;
  late SavedMoviesBloc bloc;

  const movie = Movie(
    id: 11,
    title: 'Saved',
    posterPath: '/saved.jpg',
    overview: '',
  );
  const movieTwo = Movie(
    id: 12,
    title: 'Second',
    posterPath: '/second.jpg',
    overview: '',
  );

  setUp(() {
    getSavedMovies = MockGetSavedMovies();
    deleteSavedMovie = MockDeleteSavedMovie();
    markMovieAsWatched = MockMarkMovieAsWatched();
    reorderSavedMovies = MockReorderSavedMovies();
    bloc = SavedMoviesBloc(
      getSavedMovies: getSavedMovies,
      deleteSavedMovie: deleteSavedMovie,
      markMovieAsWatched: markMovieAsWatched,
      reorderSavedMovies: reorderSavedMovies,
    );
  });

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'emits loaded when saved movies exist',
    build: () {
      when(
        () => getSavedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => [movie]);
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadSavedMoviesRequested()),
    expect: () => [
      const SavedMoviesLoading(),
      const SavedMoviesLoaded(movies: [movie]),
    ],
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'emits empty when no saved movies exist',
    build: () {
      when(
        () => getSavedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => []);
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadSavedMoviesRequested()),
    expect: () => [const SavedMoviesLoading(), const SavedMoviesEmpty()],
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'emits error when loading fails',
    build: () {
      when(
        () => getSavedMovies(useCustomOrder: true),
      ).thenThrow(Exception('db error'));
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadSavedMoviesRequested()),
    expect: () => [
      const SavedMoviesLoading(),
      const SavedMoviesError('Exception: db error'),
    ],
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'removes movie from list when delete is requested',
    build: () {
      when(() => deleteSavedMovie(id: 11)).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const SavedMoviesLoaded(movies: [movie]),
    act: (bloc) => bloc.add(const DeleteSavedMovieRequested(id: 11)),
    expect: () => const [SavedMoviesEmpty()],
    verify: (_) {
      verify(() => deleteSavedMovie(id: 11)).called(1);
    },
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'marks movie as watched and removes it from list',
    build: () {
      when(() => markMovieAsWatched(movie: movie)).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const SavedMoviesLoaded(movies: [movie]),
    act: (bloc) => bloc.add(const MarkMovieAsWatchedRequested(movie: movie)),
    expect: () => [
      const SavedMoviesEmpty(),
      const SavedMoviesNotice(movies: [], message: 'Moved to watched.'),
    ],
    verify: (_) {
      verify(() => markMovieAsWatched(movie: movie)).called(1);
    },
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'restores list when mark watched fails',
    build: () {
      when(
        () => markMovieAsWatched(movie: movie),
      ).thenThrow(Exception('db error'));
      when(
        () => getSavedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => [movie]);
      return bloc;
    },
    seed: () => const SavedMoviesLoaded(movies: [movie]),
    act: (bloc) => bloc.add(const MarkMovieAsWatchedRequested(movie: movie)),
    expect: () => [
      const SavedMoviesEmpty(),
      const SavedMoviesNotice(
        movies: [movie],
        message: 'Failed to mark as watched.',
      ),
    ],
    verify: (_) {
      verify(() => markMovieAsWatched(movie: movie)).called(1);
      verify(() => getSavedMovies(useCustomOrder: true)).called(1);
    },
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'reorders movies and persists order',
    build: () {
      when(
        () => reorderSavedMovies(orderedIds: [12, 11]),
      ).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const SavedMoviesLoaded(movies: [movie, movieTwo]),
    act: (bloc) =>
        bloc.add(const ReorderSavedMoviesRequested(movies: [movieTwo, movie])),
    expect: () => [
      const SavedMoviesLoaded(movies: [movieTwo, movie]),
    ],
    verify: (_) {
      verify(() => reorderSavedMovies(orderedIds: [12, 11])).called(1);
    },
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'restores list when reorder fails',
    build: () {
      when(
        () => reorderSavedMovies(orderedIds: [12, 11]),
      ).thenThrow(Exception('db error'));
      when(
        () => getSavedMovies(useCustomOrder: true),
      ).thenAnswer((_) async => [movie, movieTwo]);
      return bloc;
    },
    seed: () => const SavedMoviesLoaded(movies: [movie, movieTwo]),
    act: (bloc) =>
        bloc.add(const ReorderSavedMoviesRequested(movies: [movieTwo, movie])),
    expect: () => [
      const SavedMoviesLoaded(movies: [movieTwo, movie]),
      const SavedMoviesNotice(
        movies: [movie, movieTwo],
        message: 'Failed to save order.',
      ),
    ],
    verify: (_) {
      verify(() => reorderSavedMovies(orderedIds: [12, 11])).called(1);
      verify(() => getSavedMovies(useCustomOrder: true)).called(1);
    },
  );
}
