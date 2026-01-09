import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_saved_movies.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late GetSavedMovies usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = GetSavedMovies(repository);
  });

  test('returns saved movies from repository', () async {
    const movies = [
      Movie(id: 2, title: 'Saved', posterPath: '/saved.jpg', overview: ''),
    ];

    when(
      () => repository.getSavedMovies(useCustomOrder: true),
    ).thenAnswer((_) async => movies);

    final result = await usecase();

    expect(result, movies);
    verify(() => repository.getSavedMovies(useCustomOrder: true)).called(1);
  });
}
