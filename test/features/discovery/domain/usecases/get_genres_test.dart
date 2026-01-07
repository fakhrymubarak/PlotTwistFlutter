import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/genre.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_genres.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late GetGenres usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = GetGenres(repository);
  });

  test('returns genres from repository', () async {
    const genres = [Genre(id: 28, name: 'Action')];
    when(() => repository.getGenres()).thenAnswer((_) async => genres);

    final result = await usecase();

    expect(result, genres);
    verify(() => repository.getGenres()).called(1);
  });
}
