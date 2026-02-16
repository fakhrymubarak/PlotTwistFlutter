import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/app/plot_twist_app.dart';
import 'package:plot_twist/core/network/network_inspector.dart';
import 'package:plot_twist/features/auth/domain/repositories/auth_repository.dart';
import 'package:plot_twist/features/discovery/domain/entities/movie.dart';
import 'package:plot_twist/features/discovery/domain/entities/unseen_movies_page.dart';
import 'package:plot_twist/features/discovery/domain/repositories/movie_repository.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const Movie(id: 0, title: 'Fallback', posterPath: null, overview: ''),
    );
  });

  setUp(() {
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  /// Helper to register common mocks for tests that need authenticated state.
  void registerAuthenticatedMocks(MockAuthRepository authRepository) {
    when(() => authRepository.isLoggedIn()).thenAnswer((_) async => true);
    when(() => authRepository.getAccountId()).thenAnswer((_) async => 123);
    when(
      () => authRepository.getSessionId(),
    ).thenAnswer((_) async => 'test_session');
    when(
      () => authRepository.getPendingRequestToken(),
    ).thenAnswer((_) async => null);
  }

  testWidgets('renders the app shell', (WidgetTester tester) async {
    final repository = MockMovieRepository();
    final authRepository = MockAuthRepository();
    registerAuthenticatedMocks(authRepository);
    when(
      () => repository.getUnseenMovies(page: any(named: 'page')),
    ).thenAnswer((_) async => const UnseenMoviesPage(page: 1, movies: []));
    when(
      () => repository.getSavedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getWatchedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).thenAnswer((_) async => []);
    when(() => repository.getGenres()).thenAnswer((_) async => []);
    when(
      () => repository.saveMovie(movie: any(named: 'movie')),
    ).thenAnswer((_) async {});
    when(
      () => repository.discardMovie(movie: any(named: 'movie')),
    ).thenAnswer((_) async {});
    when(() => repository.syncWatchlistOnAppStart()).thenAnswer((_) async {});

    Get.put<AuthRepository>(authRepository);
    Get.put<MovieRepository>(repository);
    Get.put<NetworkInspector>(NetworkInspector.disabled());

    await tester.pumpWidget(const PlotTwistApp());
    await tester.pumpAndSettle();

    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Watched'), findsOneWidget);
  });

  testWidgets('reloads saved movies when tab is selected', (
    WidgetTester tester,
  ) async {
    final repository = MockMovieRepository();
    final authRepository = MockAuthRepository();
    registerAuthenticatedMocks(authRepository);
    when(
      () => repository.getUnseenMovies(page: any(named: 'page')),
    ).thenAnswer((_) async => const UnseenMoviesPage(page: 1, movies: []));
    when(
      () => repository.getSavedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getWatchedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).thenAnswer((_) async => []);
    when(() => repository.getGenres()).thenAnswer((_) async => []);
    when(
      () => repository.saveMovie(movie: any(named: 'movie')),
    ).thenAnswer((_) async {});
    when(
      () => repository.discardMovie(movie: any(named: 'movie')),
    ).thenAnswer((_) async {});
    when(() => repository.syncWatchlistOnAppStart()).thenAnswer((_) async {});

    Get.put<AuthRepository>(authRepository);
    Get.put<MovieRepository>(repository);
    Get.put<NetworkInspector>(NetworkInspector.disabled());

    await tester.pumpWidget(const PlotTwistApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    verify(
      () => repository.getSavedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).called(3);
  });

  testWidgets('refreshes saved movies on pull to refresh', (
    WidgetTester tester,
  ) async {
    final repository = MockMovieRepository();
    final authRepository = MockAuthRepository();
    registerAuthenticatedMocks(authRepository);
    when(
      () => repository.getUnseenMovies(page: any(named: 'page')),
    ).thenAnswer((_) async => const UnseenMoviesPage(page: 1, movies: []));
    when(
      () => repository.getSavedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getWatchedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).thenAnswer((_) async => []);
    when(() => repository.getGenres()).thenAnswer((_) async => []);
    when(
      () => repository.saveMovie(movie: any(named: 'movie')),
    ).thenAnswer((_) async {});
    when(
      () => repository.discardMovie(movie: any(named: 'movie')),
    ).thenAnswer((_) async {});
    when(() => repository.syncWatchlistOnAppStart()).thenAnswer((_) async {});

    Get.put<AuthRepository>(authRepository);
    Get.put<MovieRepository>(repository);
    Get.put<NetworkInspector>(NetworkInspector.disabled());

    await tester.pumpWidget(const PlotTwistApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();

    verify(
      () => repository.getSavedMovies(
        useCustomOrder: any(named: 'useCustomOrder'),
      ),
    ).called(4);
  });
}
