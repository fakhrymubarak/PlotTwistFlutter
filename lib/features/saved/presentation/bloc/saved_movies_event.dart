import 'package:equatable/equatable.dart';

import '../../../discovery/domain/entities/movie.dart';

sealed class SavedMoviesEvent extends Equatable {
  const SavedMoviesEvent();

  @override
  List<Object?> get props => [];
}

final class LoadSavedMoviesRequested extends SavedMoviesEvent {
  const LoadSavedMoviesRequested();
}

final class DeleteSavedMovieRequested extends SavedMoviesEvent {
  const DeleteSavedMovieRequested({required this.id});

  final int id;

  @override
  List<Object?> get props => [id];
}

final class MarkMovieAsWatchedRequested extends SavedMoviesEvent {
  const MarkMovieAsWatchedRequested({required this.movie});

  final Movie movie;

  @override
  List<Object?> get props => [movie];
}

final class ReorderSavedMoviesRequested extends SavedMoviesEvent {
  const ReorderSavedMoviesRequested({required this.movies});

  final List<Movie> movies;

  @override
  List<Object?> get props => [movies];
}
