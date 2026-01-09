import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/reorder_saved_movies.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late ReorderSavedMovies usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = ReorderSavedMovies(repository);
  });

  test('delegates reorder to repository', () async {
    when(
      () => repository.reorderSavedMovies(orderedIds: [3, 1]),
    ).thenAnswer((_) async {});

    await usecase(orderedIds: [3, 1]);

    verify(() => repository.reorderSavedMovies(orderedIds: [3, 1])).called(1);
  });
}
