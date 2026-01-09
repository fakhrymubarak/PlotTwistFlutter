import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';
import 'package:plot_twist/features/discovery/domain/usecases/sync_watchlist_on_app_start.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;
  late SyncWatchlistOnAppStart usecase;

  setUp(() {
    repository = MockMovieRepository();
    usecase = SyncWatchlistOnAppStart(repository);
  });

  test('delegates watchlist sync to repository', () async {
    when(() => repository.syncWatchlistOnAppStart()).thenAnswer((_) async {});

    await usecase();

    verify(() => repository.syncWatchlistOnAppStart()).called(1);
  });
}
