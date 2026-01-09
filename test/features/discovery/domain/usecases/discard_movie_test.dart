import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/discard_movie.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late DiscardMovie usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = DiscardMovie(repository);
  });

  test('delegates discard to repository', () async {
    const movie = Movie(
      id: 12,
      title: 'Discarded',
      posterPath: '/discarded.jpg',
      overview: '',
    );

    when(() => repository.discardMovie(movie: movie)).thenAnswer((_) async {});

    await usecase(movie: movie);

    verify(() => repository.discardMovie(movie: movie)).called(1);
  });
}
