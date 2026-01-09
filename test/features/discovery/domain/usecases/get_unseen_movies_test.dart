import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/entities/unseen_movies_page.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/get_unseen_movies.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late GetUnseenMovies usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = GetUnseenMovies(repository);
  });

  test('returns unseen movies page from repository', () async {
    const page = UnseenMoviesPage(
      page: 1,
      movies: [
        Movie(id: 1, title: 'Test', posterPath: '/poster.jpg', overview: ''),
      ],
    );

    when(
      () => repository.getUnseenMovies(page: 1),
    ).thenAnswer((_) async => page);

    final result = await usecase(page: 1);

    expect(result, page);
    verify(() => repository.getUnseenMovies(page: 1)).called(1);
  });
}
