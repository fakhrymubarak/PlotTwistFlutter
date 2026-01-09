import 'package:equatable/equatable.dart';

import '../../../discovery/domain/entities/movie.dart';

sealed class WatchedMoviesEvent extends Equatable {
  const WatchedMoviesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadWatchedMoviesRequested extends WatchedMoviesEvent {
  const LoadWatchedMoviesRequested();
}

final class MarkMovieAsSavedRequested extends WatchedMoviesEvent {
  const MarkMovieAsSavedRequested({required this.movie});

  final Movie movie;

  @override
  List<Object?> get props => [movie];
}

final class ReorderWatchedMoviesRequested extends WatchedMoviesEvent {
  const ReorderWatchedMoviesRequested({required this.movies});

  final List<Movie> movies;

  @override
  List<Object?> get props => [movies];
}
