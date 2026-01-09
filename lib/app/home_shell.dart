import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../features/discovery/presentation/pages/swipe_screen.dart';
import '../features/discovery/domain/repositories/movie_repository.dart';
import '../features/discovery/domain/usecases/delete_saved_movie.dart';
import '../features/discovery/domain/usecases/get_saved_movies.dart';
import '../features/discovery/domain/usecases/get_watched_movies.dart';
import '../features/discovery/domain/usecases/mark_movie_as_saved.dart';
import '../features/discovery/domain/usecases/mark_movie_as_watched.dart';
import '../features/discovery/domain/usecases/reorder_saved_movies.dart';
import '../features/discovery/domain/usecases/reorder_watched_movies.dart';
import '../features/discovery/domain/usecases/sync_watchlist_on_app_start.dart';
import '../features/saved/presentation/pages/saved_movies_screen.dart';
import '../features/saved/presentation/bloc/saved_movies_bloc.dart';
import '../features/saved/presentation/bloc/saved_movies_event.dart';
import '../features/watched/presentation/bloc/watched_movies_bloc.dart';
import '../features/watched/presentation/bloc/watched_movies_event.dart';
import '../features/watched/presentation/pages/watched_movies_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  late final SavedMoviesBloc _savedMoviesBloc;
  late final WatchedMoviesBloc _watchedMoviesBloc;

  @override
  void initState() {
    super.initState();
    final repository = Get.find<MovieRepository>();
    final syncWatchlistOnAppStart = SyncWatchlistOnAppStart(repository);
    _savedMoviesBloc = SavedMoviesBloc(
      getSavedMovies: GetSavedMovies(repository),
      deleteSavedMovie: DeleteSavedMovie(repository),
      markMovieAsWatched: MarkMovieAsWatched(repository),
      reorderSavedMovies: ReorderSavedMovies(repository),
    )..add(const LoadSavedMoviesRequested());
    _watchedMoviesBloc = WatchedMoviesBloc(
      getWatchedMovies: GetWatchedMovies(repository),
      markMovieAsSaved: MarkMovieAsSaved(repository),
      reorderWatchedMovies: ReorderWatchedMovies(repository),
    )..add(const LoadWatchedMoviesRequested());

    unawaited(_syncWatchlistOnStart(syncWatchlistOnAppStart));
  }

  @override
  void dispose() {
    _savedMoviesBloc.close();
    _watchedMoviesBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const SwipeScreen(),
          SavedMoviesScreen(bloc: _savedMoviesBloc),
          WatchedMoviesScreen(bloc: _watchedMoviesBloc),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: _onTabSelected,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.swipe), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
          BottomNavigationBarItem(
            icon: Icon(Icons.visibility),
            label: 'Watched',
          ),
        ],
      ),
    );
  }

  void _onTabSelected(int value) {
    setState(() => _index = value);
    if (value == 1) {
      _savedMoviesBloc.add(const LoadSavedMoviesRequested());
    } else if (value == 2) {
      _watchedMoviesBloc.add(const LoadWatchedMoviesRequested());
    }
  }

  Future<void> _syncWatchlistOnStart(
    SyncWatchlistOnAppStart syncWatchlistOnAppStart,
  ) async {
    try {
      await syncWatchlistOnAppStart();
    } catch (_) {
      // Ignore sync errors; saved list stays local.
    }
    if (mounted) {
      _savedMoviesBloc.add(const LoadSavedMoviesRequested());
    }
  }
}
