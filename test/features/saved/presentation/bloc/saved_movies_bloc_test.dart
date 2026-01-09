import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/usecases/delete_saved_movie.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_saved_movies.dart';
import 'package:plot_twist/features/discovery/domain/usecases/mark_movie_as_watched.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_bloc.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_event.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_state.dart';

class MockGetSavedMovies extends Mock implements GetSavedMovies {}

class MockDeleteSavedMovie extends Mock implements DeleteSavedMovie {}

class MockMarkMovieAsWatched extends Mock implements MarkMovieAsWatched {}

void main() {
  late MockGetSavedMovies getSavedMovies;
  late MockDeleteSavedMovie deleteSavedMovie;
  late MockMarkMovieAsWatched markMovieAsWatched;
  late SavedMoviesBloc bloc;

  const movie = Movie(
    id: 11,
    title: 'Saved',
    posterPath: '/saved.jpg',
    overview: '',
  );

  setUp(() {
    getSavedMovies = MockGetSavedMovies();
    deleteSavedMovie = MockDeleteSavedMovie();
    markMovieAsWatched = MockMarkMovieAsWatched();
    bloc = SavedMoviesBloc(
      getSavedMovies: getSavedMovies,
      deleteSavedMovie: deleteSavedMovie,
      markMovieAsWatched: markMovieAsWatched,
    );
  });

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'emits loaded when saved movies exist',
    build: () {
      when(() => getSavedMovies()).thenAnswer((_) async => [movie]);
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
      when(() => getSavedMovies()).thenAnswer((_) async => []);
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadSavedMoviesRequested()),
    expect: () => [const SavedMoviesLoading(), const SavedMoviesEmpty()],
  );

  blocTest<SavedMoviesBloc, SavedMoviesState>(
    'emits error when loading fails',
    build: () {
      when(() => getSavedMovies()).thenThrow(Exception('db error'));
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
      when(() => getSavedMovies()).thenAnswer((_) async => [movie]);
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
      verify(() => getSavedMovies()).called(1);
    },
  );
}
