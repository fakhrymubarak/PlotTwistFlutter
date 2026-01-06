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
    throw UnimplementedError();
  }

  Future<void> _onSwipeRight(SwipeRight event, Emitter<SwipeState> emit) async {
    throw UnimplementedError();
  }

  Future<void> _onSwipeLeft(SwipeLeft event, Emitter<SwipeState> emit) async {
    throw UnimplementedError();
  }
}
