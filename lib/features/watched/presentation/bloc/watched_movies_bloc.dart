import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../discovery/domain/entities/movie.dart';
import '../../../discovery/domain/usecases/get_watched_movies.dart';
import '../../../discovery/domain/usecases/mark_movie_as_saved.dart';
import '../../../discovery/domain/usecases/reorder_watched_movies.dart';
import 'watched_movies_event.dart';
import 'watched_movies_state.dart';

class WatchedMoviesBloc extends Bloc<WatchedMoviesEvent, WatchedMoviesState> {
  WatchedMoviesBloc({
    required GetWatchedMovies getWatchedMovies,
    required MarkMovieAsSaved markMovieAsSaved,
    required ReorderWatchedMovies reorderWatchedMovies,
  }) : _getWatchedMovies = getWatchedMovies,
       _markMovieAsSaved = markMovieAsSaved,
       _reorderWatchedMovies = reorderWatchedMovies,
       super(const WatchedMoviesLoading()) {
    on<LoadWatchedMoviesRequested>(_onLoadWatchedMoviesRequested);
    on<MarkMovieAsSavedRequested>(_onMarkMovieAsSavedRequested);
    on<ReorderWatchedMoviesRequested>(_onReorderWatchedMoviesRequested);
  }

  final GetWatchedMovies _getWatchedMovies;
  final MarkMovieAsSaved _markMovieAsSaved;
  final ReorderWatchedMovies _reorderWatchedMovies;

  Future<void> _onLoadWatchedMoviesRequested(
    LoadWatchedMoviesRequested event,
    Emitter<WatchedMoviesState> emit,
  ) async {
    emit(const WatchedMoviesLoading());
    try {
      final movies = await _getWatchedMovies(useCustomOrder: true);
      if (movies.isEmpty) {
        emit(const WatchedMoviesEmpty());
      } else {
        emit(WatchedMoviesLoaded(movies: movies));
      }
    } catch (error) {
      emit(WatchedMoviesError(error.toString()));
    }
  }

  Future<void> _onMarkMovieAsSavedRequested(
    MarkMovieAsSavedRequested event,
    Emitter<WatchedMoviesState> emit,
  ) async {
    final currentMovies = _moviesFromState(state);
    if (currentMovies == null) {
      return;
    }

    final updated = currentMovies
        .where((movie) => movie.id != event.movie.id)
        .toList();
    _emitMovies(emit, updated);

    try {
      await _markMovieAsSaved(movie: event.movie);
      emit(
        WatchedMoviesNotice(movies: updated, message: 'Moved back to saved.'),
      );
    } catch (_) {
      final refreshed = await _getWatchedMovies(useCustomOrder: true);
      emit(
        WatchedMoviesNotice(
          movies: refreshed,
          message: 'Failed to move back to saved.',
        ),
      );
    }
  }

  Future<void> _onReorderWatchedMoviesRequested(
    ReorderWatchedMoviesRequested event,
    Emitter<WatchedMoviesState> emit,
  ) async {
    final updated = List<Movie>.from(event.movies);
    _emitMovies(emit, updated);

    try {
      await _reorderWatchedMovies(
        orderedIds: updated.map((movie) => movie.id).toList(),
      );
    } catch (_) {
      final refreshed = await _getWatchedMovies(useCustomOrder: true);
      emit(
        WatchedMoviesNotice(
          movies: refreshed,
          message: 'Failed to save order.',
        ),
      );
    }
  }

  List<Movie>? _moviesFromState(WatchedMoviesState currentState) {
    if (currentState is WatchedMoviesLoaded) {
      return currentState.movies;
    }
    if (currentState is WatchedMoviesNotice) {
      return currentState.movies;
    }
    return null;
  }

  void _emitMovies(Emitter<WatchedMoviesState> emit, List<Movie> movies) {
    if (movies.isEmpty) {
      emit(const WatchedMoviesEmpty());
    } else {
      emit(WatchedMoviesLoaded(movies: movies));
    }
  }
}
