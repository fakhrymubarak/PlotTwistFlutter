import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/movie.dart';
import '../../domain/usecases/get_unseen_movies.dart';
import '../../domain/usecases/discard_movie.dart';
import '../../domain/usecases/save_movie.dart';
import 'swipe_event.dart';
import 'swipe_state.dart';

class SwipeBloc extends Bloc<SwipeEvent, SwipeState> {
  SwipeBloc({
    required GetUnseenMovies getUnseenMovies,
    required SaveMovie saveMovie,
    required DiscardMovie discardMovie,
  }) : _getUnseenMovies = getUnseenMovies,
       _saveMovie = saveMovie,
       _discardMovie = discardMovie,
       super(const SwipeLoading()) {
    on<LoadMoviesRequested>(_onLoadMoviesRequested);
    on<LoadMoreRequested>(_onLoadMoreRequested);
    on<SwipeRight>(_onSwipeRight);
    on<SwipeLeft>(_onSwipeLeft);
  }

  final GetUnseenMovies _getUnseenMovies;
  final SaveMovie _saveMovie;
  final DiscardMovie _discardMovie;
  bool _isLoadingMore = false;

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

  Future<void> _onLoadMoreRequested(
    LoadMoreRequested event,
    Emitter<SwipeState> emit,
  ) async {
    if (_isLoadingMore) {
      return;
    }
    final currentState = state;
    if (currentState is! SwipeLoaded) {
      return;
    }

    _isLoadingMore = true;
    try {
      final result = await _getUnseenMovies(page: event.page);
      if (result.movies.isEmpty) {
        return;
      }
      final combined = List<Movie>.from(currentState.movies)
        ..addAll(result.movies);
      emit(SwipeLoaded(movies: combined, nextPage: result.page + 1));
    } catch (_) {
      return;
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> _onSwipeRight(SwipeRight event, Emitter<SwipeState> emit) async {
    unawaited(_saveMovie(movie: event.movie));
  }

  Future<void> _onSwipeLeft(SwipeLeft event, Emitter<SwipeState> emit) async {
    unawaited(_discardMovie(movie: event.movie));
  }
}
