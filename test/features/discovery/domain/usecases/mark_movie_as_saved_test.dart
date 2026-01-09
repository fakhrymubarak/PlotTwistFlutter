import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/mark_movie_as_saved.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late MarkMovieAsSaved usecase;

  const movie = Movie(
    id: 12,
    title: 'Saved',
    posterPath: '/saved.jpg',
    overview: '',
  );

  setUp(() {
    repository = MockMovieRepository();
    usecase = MarkMovieAsSaved(repository);
  });

  test('saves movie interaction as saved', () async {
    when(
      () => repository.saveMovieInteraction(
        movie: movie,
        status: MovieStatus.saved,
      ),
    ).thenAnswer((_) async {});

    await usecase(movie: movie);

    verify(
      () => repository.saveMovieInteraction(
        movie: movie,
        status: MovieStatus.saved,
      ),
    ).called(1);
  });
}
