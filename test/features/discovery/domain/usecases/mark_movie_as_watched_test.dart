import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/mark_movie_as_watched.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late MarkMovieAsWatched usecase;

  const movie = Movie(
    id: 10,
    title: 'Watched',
    posterPath: '/watched.jpg',
    overview: '',
  );

  setUp(() {
    repository = MockMovieRepository();
    usecase = MarkMovieAsWatched(repository);
  });

  test('saves movie interaction as watched', () async {
    when(
      () => repository.saveMovieInteraction(
        movie: movie,
        status: MovieStatus.watched,
      ),
    ).thenAnswer((_) async {});

    await usecase(movie: movie);

    verify(
      () => repository.saveMovieInteraction(
        movie: movie,
        status: MovieStatus.watched,
      ),
    ).called(1);
  });
}
