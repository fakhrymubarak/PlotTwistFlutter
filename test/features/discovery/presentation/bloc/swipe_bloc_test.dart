import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/entities/unseen_movies_page.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_unseen_movies.dart';
import 'package:plot_twist/features/discovery/domain/usecases/discard_movie.dart';
import 'package:plot_twist/features/discovery/domain/usecases/save_movie.dart';
import 'package:plot_twist/features/discovery/presentation/bloc/swipe_bloc.dart';
import 'package:plot_twist/features/discovery/presentation/bloc/swipe_event.dart';
import 'package:plot_twist/features/discovery/presentation/bloc/swipe_state.dart';

class MockGetUnseenMovies extends Mock implements GetUnseenMovies {}

class MockSaveMovie extends Mock implements SaveMovie {}

class MockDiscardMovie extends Mock implements DiscardMovie {}

void main() {
  late MockGetUnseenMovies getUnseenMovies;
  late MockSaveMovie saveMovie;
  late MockDiscardMovie discardMovie;
  late SwipeBloc bloc;

  const movie = Movie(
    id: 1,
    title: 'Movie',
    posterPath: '/poster.jpg',
    overview: '',
  );

  setUpAll(() {
    registerFallbackValue(movie);
  });

  setUp(() {
    getUnseenMovies = MockGetUnseenMovies();
    saveMovie = MockSaveMovie();
    discardMovie = MockDiscardMovie();
    bloc = SwipeBloc(
      getUnseenMovies: getUnseenMovies,
      saveMovie: saveMovie,
      discardMovie: discardMovie,
    );
  });

  blocTest<SwipeBloc, SwipeState>(
    'emits loaded when movies are returned',
    build: () {
      when(() => getUnseenMovies(page: 1)).thenAnswer(
        (_) async => const UnseenMoviesPage(page: 1, movies: [movie]),
      );
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadMoviesRequested(page: 1)),
    expect: () => [
      const SwipeLoading(),
      const SwipeLoaded(movies: [movie], nextPage: 2),
    ],
    verify: (_) {
      verify(() => getUnseenMovies(page: 1)).called(1);
    },
  );

  blocTest<SwipeBloc, SwipeState>(
    'emits empty when no movies are returned',
    build: () {
      when(
        () => getUnseenMovies(page: 1),
      ).thenAnswer((_) async => const UnseenMoviesPage(page: 1, movies: []));
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadMoviesRequested(page: 1)),
    expect: () => [const SwipeLoading(), const SwipeEmpty()],
  );

  blocTest<SwipeBloc, SwipeState>(
    'saves movie interaction on swipe right',
    build: () {
      when(
        () => saveMovie(movie: any(named: 'movie')),
      ).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const SwipeLoaded(movies: [movie], nextPage: 2),
    act: (bloc) => bloc.add(const SwipeRight(movie: movie)),
    verify: (_) {
      verify(() => saveMovie(movie: movie)).called(1);
    },
  );

  blocTest<SwipeBloc, SwipeState>(
    'does not emit states on swipe left',
    build: () {
      when(
        () => discardMovie(movie: any(named: 'movie')),
      ).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const SwipeLoaded(
      movies: [
        Movie(id: 1, title: 'Movie', posterPath: '/poster.jpg', overview: ''),
        Movie(id: 2, title: 'Next', posterPath: '/next.jpg', overview: ''),
      ],
      nextPage: 2,
    ),
    act: (bloc) => bloc.add(const SwipeLeft(movie: movie)),
    expect: () => const <SwipeState>[],
    verify: (_) {
      verify(() => discardMovie(movie: movie)).called(1);
    },
  );

  blocTest<SwipeBloc, SwipeState>(
    'appends movies when load more is requested',
    build: () {
      when(() => getUnseenMovies(page: 2)).thenAnswer(
        (_) async => const UnseenMoviesPage(
          page: 2,
          movies: [
            Movie(id: 3, title: 'More', posterPath: '/more.jpg', overview: ''),
          ],
        ),
      );
      return bloc;
    },
    seed: () => const SwipeLoaded(movies: [movie], nextPage: 2),
    act: (bloc) => bloc.add(const LoadMoreRequested(page: 2)),
    expect: () => const [
      SwipeLoaded(
        movies: [
          Movie(id: 1, title: 'Movie', posterPath: '/poster.jpg', overview: ''),
          Movie(id: 3, title: 'More', posterPath: '/more.jpg', overview: ''),
        ],
        nextPage: 3,
      ),
    ],
  );
}
