import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_watched_movies.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late GetWatchedMovies usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = GetWatchedMovies(repository);
  });

  test('returns watched movies from repository', () async {
    const movies = [
      Movie(id: 3, title: 'Watched', posterPath: '/watched.jpg', overview: ''),
    ];

    when(
      () => repository.getWatchedMovies(useCustomOrder: true),
    ).thenAnswer((_) async => movies);

    final result = await usecase();

    expect(result, movies);
    verify(() => repository.getWatchedMovies(useCustomOrder: true)).called(1);
  });
}
