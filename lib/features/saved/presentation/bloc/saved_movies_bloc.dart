import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../discovery/domain/usecases/get_saved_movies.dart';
import 'saved_movies_event.dart';
import 'saved_movies_state.dart';

class SavedMoviesBloc extends Bloc<SavedMoviesEvent, SavedMoviesState> {
  SavedMoviesBloc({required GetSavedMovies getSavedMovies})
      : _getSavedMovies = getSavedMovies,
        super(const SavedMoviesLoading()) {
    on<LoadSavedMoviesRequested>(_onLoadSavedMoviesRequested);
  }

  final GetSavedMovies _getSavedMovies;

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
}
