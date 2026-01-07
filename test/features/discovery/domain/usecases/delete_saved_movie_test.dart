import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/delete_saved_movie.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late DeleteSavedMovie usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = DeleteSavedMovie(repository);
  });

  test('delegates deletion to repository', () async {
    when(() => repository.deleteSavedMovie(id: 1)).thenAnswer((_) async {});

    await usecase(id: 1);

    verify(() => repository.deleteSavedMovie(id: 1)).called(1);
  });
}
