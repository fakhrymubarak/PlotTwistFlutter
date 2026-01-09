import 'package:equatable/equatable.dart';

import '../../../discovery/domain/entities/movie.dart';

sealed class WatchedMoviesState extends Equatable {
  const WatchedMoviesState();

  @override
  List<Object?> get props => [];
}

final class WatchedMoviesLoading extends WatchedMoviesState {
  const WatchedMoviesLoading();
}

final class WatchedMoviesLoaded extends WatchedMoviesState {
  const WatchedMoviesLoaded({required this.movies});

  final List<Movie> movies;

  @override
  List<Object?> get props => [movies];
}

final class WatchedMoviesNotice extends WatchedMoviesState {
  const WatchedMoviesNotice({required this.movies, required this.message});

  final List<Movie> movies;
  final String message;

  @override
  List<Object?> get props => [movies, message];
}

final class WatchedMoviesEmpty extends WatchedMoviesState {
  const WatchedMoviesEmpty();
}

final class WatchedMoviesError extends WatchedMoviesState {
  const WatchedMoviesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
