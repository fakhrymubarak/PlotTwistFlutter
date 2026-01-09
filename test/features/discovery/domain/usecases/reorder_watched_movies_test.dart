import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/reorder_watched_movies.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late ReorderWatchedMovies usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = ReorderWatchedMovies(repository);
  });

  test('delegates reorder to repository', () async {
    when(
      () => repository.reorderWatchedMovies(orderedIds: [2, 4]),
    ).thenAnswer((_) async {});

    await usecase(orderedIds: [2, 4]);

    verify(() => repository.reorderWatchedMovies(orderedIds: [2, 4])).called(1);
  });
}
