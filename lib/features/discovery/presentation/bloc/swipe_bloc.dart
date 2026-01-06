import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/movie.dart';
import '../../domain/usecases/get_unseen_movies.dart';
import '../../domain/usecases/save_movie_interaction.dart';
import 'swipe_event.dart';
import 'swipe_state.dart';

class SwipeBloc extends Bloc<SwipeEvent, SwipeState> {
  SwipeBloc({
    required GetUnseenMovies getUnseenMovies,
    required SaveMovieInteraction saveMovieInteraction,
  })  : _getUnseenMovies = getUnseenMovies,
        _saveMovieInteraction = saveMovieInteraction,
        super(const SwipeLoading()) {
    on<LoadMoviesRequested>(_onLoadMoviesRequested);
    on<SwipeRight>(_onSwipeRight);
    on<SwipeLeft>(_onSwipeLeft);
  }

  final GetUnseenMovies _getUnseenMovies;
  final SaveMovieInteraction _saveMovieInteraction;

  Future<void> _onLoadMoviesRequested(
    LoadMoviesRequested event,
    Emitter<SwipeState> emit,
  ) async {
    emit(const SwipeLoading());
    try {
      final result = await _getUnseenMovies(page: event.page);
      if (result.movies.isEmpty) {
        emit(const SwipeEmpty());
      } else {
        emit(SwipeLoaded(movies: result.movies, nextPage: result.page + 1));
      }
    } catch (error) {
      emit(SwipeError(error.toString()));
    }
  }

  Future<void> _onSwipeRight(SwipeRight event, Emitter<SwipeState> emit) async {
    await _saveMovieInteraction(
      movie: event.movie,
      status: MovieStatus.saved,
    );
    _removeSwipedMovie(event.movie, emit);
  }

  Future<void> _onSwipeLeft(SwipeLeft event, Emitter<SwipeState> emit) async {
    await _saveMovieInteraction(
      movie: event.movie,
      status: MovieStatus.discarded,
    );
    _removeSwipedMovie(event.movie, emit);
  }

  void _removeSwipedMovie(Movie movie, Emitter<SwipeState> emit) {
    final currentState = state;
    if (currentState is SwipeLoaded) {
      final updated = List<Movie>.from(currentState.movies)
        ..remove(movie);
      if (updated.isEmpty) {
        emit(const SwipeEmpty());
      } else {
        emit(SwipeLoaded(movies: updated, nextPage: currentState.nextPage));
      }
    }
  }
}
