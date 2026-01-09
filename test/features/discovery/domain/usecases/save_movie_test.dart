import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/save_movie.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late SaveMovie usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = SaveMovie(repository);
  });

  test('delegates save to repository', () async {
    const movie = Movie(
      id: 10,
      title: 'Saved',
      posterPath: '/saved.jpg',
      overview: '',
    );

    when(() => repository.saveMovie(movie: movie)).thenAnswer((_) async {});

    await usecase(movie: movie);

    verify(() => repository.saveMovie(movie: movie)).called(1);
  });
}
