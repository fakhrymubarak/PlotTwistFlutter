import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/save_movie_interaction.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late SaveMovieInteraction usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = SaveMovieInteraction(repository);
  });

  test('delegates save interaction to repository', () async {
    const movie = Movie(
      id: 10,
      title: 'Saved',
      posterPath: '/saved.jpg',
      overview: '',
    );

    when(
      () => repository.saveMovieInteraction(
        movie: movie,
        status: MovieStatus.saved,
      ),
    ).thenAnswer((_) async {});

    await usecase(movie: movie, status: MovieStatus.saved);

    verify(
      () => repository.saveMovieInteraction(
        movie: movie,
        status: MovieStatus.saved,
      ),
    ).called(1);
  });
}
