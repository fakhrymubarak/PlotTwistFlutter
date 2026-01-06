import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_saved_movies.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_bloc.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_event.dart';
import 'package:plot_twist/features/saved/presentation/bloc/saved_movies_state.dart';

class MockGetSavedMovies extends Mock implements GetSavedMovies {}

void main() {
  late MockGetSavedMovies getSavedMovies;
  late SavedMoviesBloc bloc;

  const movie = Movie(
    id: 11,
    title: 'Saved',
    posterPath: '/saved.jpg',
    overview: '',
  );

  setUp(() {
    getSavedMovies = MockGetSavedMovies();
    bloc = SavedMoviesBloc(getSavedMovies: getSavedMovies);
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
    expect: () => [
      const SavedMoviesLoading(),
      const SavedMoviesEmpty(),
    ],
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
}
