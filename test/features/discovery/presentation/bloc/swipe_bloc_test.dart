import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/entities/unseen_movies_page.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_unseen_movies.dart';
import 'package:plot_twist/features/discovery/domain/usecases/save_movie_interaction.dart';
import 'package:plot_twist/features/discovery/presentation/bloc/swipe_bloc.dart';
import 'package:plot_twist/features/discovery/presentation/bloc/swipe_event.dart';
import 'package:plot_twist/features/discovery/presentation/bloc/swipe_state.dart';

class MockGetUnseenMovies extends Mock implements GetUnseenMovies {}

class MockSaveMovieInteraction extends Mock implements SaveMovieInteraction {}

void main() {
  late MockGetUnseenMovies getUnseenMovies;
  late MockSaveMovieInteraction saveMovieInteraction;
  late SwipeBloc bloc;

  const movie = Movie(
    id: 1,
    title: 'Movie',
    posterPath: '/poster.jpg',
    overview: '',
  );

  setUpAll(() {
    registerFallbackValue(movie);
    registerFallbackValue(MovieStatus.saved);
  });

  setUp(() {
    getUnseenMovies = MockGetUnseenMovies();
    saveMovieInteraction = MockSaveMovieInteraction();
    bloc = SwipeBloc(
      getUnseenMovies: getUnseenMovies,
      saveMovieInteraction: saveMovieInteraction,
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
      when(() => getUnseenMovies(page: 1)).thenAnswer(
        (_) async => const UnseenMoviesPage(page: 1, movies: []),
      );
      return bloc;
    },
    act: (bloc) => bloc.add(const LoadMoviesRequested(page: 1)),
    expect: () => [
      const SwipeLoading(),
      const SwipeEmpty(),
    ],
  );

  blocTest<SwipeBloc, SwipeState>(
    'saves movie interaction on swipe right',
    build: () {
      when(() => saveMovieInteraction(
            movie: any(named: 'movie'),
            status: any(named: 'status'),
          )).thenAnswer((_) async {});
      return bloc;
    },
    seed: () => const SwipeLoaded(movies: [movie], nextPage: 2),
    act: (bloc) => bloc.add(const SwipeRight(movie: movie)),
    verify: (_) {
      verify(() => saveMovieInteraction(movie: movie, status: MovieStatus.saved))
          .called(1);
    },
  );

  blocTest<SwipeBloc, SwipeState>(
    'does not emit states on swipe left',
    build: () {
      when(() => saveMovieInteraction(
            movie: any(named: 'movie'),
            status: any(named: 'status'),
          )).thenAnswer((_) async {});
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
      verify(() => saveMovieInteraction(
            movie: movie,
            status: MovieStatus.discarded,
          )).called(1);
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
