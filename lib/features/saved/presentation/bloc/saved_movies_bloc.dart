import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../discovery/domain/entities/movie.dart';
import '../../../discovery/domain/usecases/delete_saved_movie.dart';
import '../../../discovery/domain/usecases/get_saved_movies.dart';
import '../../../discovery/domain/usecases/mark_movie_as_watched.dart';
import '../../../discovery/domain/usecases/reorder_saved_movies.dart';
import 'saved_movies_event.dart';
import 'saved_movies_state.dart';

class SavedMoviesBloc extends Bloc<SavedMoviesEvent, SavedMoviesState> {
  SavedMoviesBloc({
    required GetSavedMovies getSavedMovies,
    required DeleteSavedMovie deleteSavedMovie,
    required MarkMovieAsWatched markMovieAsWatched,
    required ReorderSavedMovies reorderSavedMovies,
  }) : _getSavedMovies = getSavedMovies,
       _deleteSavedMovie = deleteSavedMovie,
       _markMovieAsWatched = markMovieAsWatched,
       _reorderSavedMovies = reorderSavedMovies,
       super(const SavedMoviesLoading()) {
    on<LoadSavedMoviesRequested>(_onLoadSavedMoviesRequested);
    on<DeleteSavedMovieRequested>(_onDeleteSavedMovieRequested);
    on<MarkMovieAsWatchedRequested>(_onMarkMovieAsWatchedRequested);
    on<ReorderSavedMoviesRequested>(_onReorderSavedMoviesRequested);
  }

  final GetSavedMovies _getSavedMovies;
  final DeleteSavedMovie _deleteSavedMovie;
  final MarkMovieAsWatched _markMovieAsWatched;
  final ReorderSavedMovies _reorderSavedMovies;

  Future<void> _onLoadSavedMoviesRequested(
    LoadSavedMoviesRequested event,
    Emitter<SavedMoviesState> emit,
  ) async {
    emit(const SavedMoviesLoading());
    try {
      final movies = await _getSavedMovies(useCustomOrder: true);
      if (movies.isEmpty) {
        emit(const SavedMoviesEmpty());
      } else {
        emit(SavedMoviesLoaded(movies: movies));
      }
    } catch (error) {
      emit(SavedMoviesError(error.toString()));
    }
  }

  Future<void> _onDeleteSavedMovieRequested(
    DeleteSavedMovieRequested event,
    Emitter<SavedMoviesState> emit,
  ) async {
    final currentMovies = _moviesFromState(state);
    if (currentMovies != null) {
      final updated = currentMovies
          .where((movie) => movie.id != event.id)
          .toList();
      _emitMovies(emit, updated);
    }

    unawaited(_deleteSavedMovie(id: event.id));
  }

  Future<void> _onMarkMovieAsWatchedRequested(
    MarkMovieAsWatchedRequested event,
    Emitter<SavedMoviesState> emit,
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
      await _markMovieAsWatched(movie: event.movie);
      emit(SavedMoviesNotice(movies: updated, message: 'Moved to watched.'));
    } catch (_) {
      final refreshed = await _getSavedMovies(useCustomOrder: true);
      emit(
        SavedMoviesNotice(
          movies: refreshed,
          message: 'Failed to mark as watched.',
        ),
      );
    }
  }

  Future<void> _onReorderSavedMoviesRequested(
    ReorderSavedMoviesRequested event,
    Emitter<SavedMoviesState> emit,
  ) async {
    final updated = List<Movie>.from(event.movies);
    _emitMovies(emit, updated);

    try {
      await _reorderSavedMovies(
        orderedIds: updated.map((movie) => movie.id).toList(),
      );
    } catch (_) {
      final refreshed = await _getSavedMovies(useCustomOrder: true);
      emit(
        SavedMoviesNotice(movies: refreshed, message: 'Failed to save order.'),
      );
    }
  }

  List<Movie>? _moviesFromState(SavedMoviesState currentState) {
    if (currentState is SavedMoviesLoaded) {
      return currentState.movies;
    }
    if (currentState is SavedMoviesNotice) {
      return currentState.movies;
    }
    return null;
  }

  void _emitMovies(Emitter<SavedMoviesState> emit, List<Movie> movies) {
    if (movies.isEmpty) {
      emit(const SavedMoviesEmpty());
    } else {
      emit(SavedMoviesLoaded(movies: movies));
    }
  }
}
