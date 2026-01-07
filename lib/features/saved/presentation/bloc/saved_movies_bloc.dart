import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../discovery/domain/usecases/delete_saved_movie.dart';
import '../../../discovery/domain/usecases/get_saved_movies.dart';
import 'saved_movies_event.dart';
import 'saved_movies_state.dart';

class SavedMoviesBloc extends Bloc<SavedMoviesEvent, SavedMoviesState> {
  SavedMoviesBloc({
    required GetSavedMovies getSavedMovies,
    required DeleteSavedMovie deleteSavedMovie,
  })  : _getSavedMovies = getSavedMovies,
        _deleteSavedMovie = deleteSavedMovie,
        super(const SavedMoviesLoading()) {
    on<LoadSavedMoviesRequested>(_onLoadSavedMoviesRequested);
    on<DeleteSavedMovieRequested>(_onDeleteSavedMovieRequested);
  }

  final GetSavedMovies _getSavedMovies;
  final DeleteSavedMovie _deleteSavedMovie;

  Future<void> _onLoadSavedMoviesRequested(
    LoadSavedMoviesRequested event,
    Emitter<SavedMoviesState> emit,
  ) async {
    emit(const SavedMoviesLoading());
    try {
      final movies = await _getSavedMovies();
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
    final currentState = state;
    if (currentState is SavedMoviesLoaded) {
      final updated = currentState.movies
          .where((movie) => movie.id != event.id)
          .toList();
      if (updated.isEmpty) {
        emit(const SavedMoviesEmpty());
      } else {
        emit(SavedMoviesLoaded(movies: updated));
      }
    }

    unawaited(_deleteSavedMovie(id: event.id));
  }
}
