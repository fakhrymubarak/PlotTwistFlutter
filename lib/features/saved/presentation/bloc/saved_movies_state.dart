import 'package:equatable/equatable.dart';

import '../../../discovery/domain/entities/movie.dart';

sealed class SavedMoviesState extends Equatable {
  const SavedMoviesState();

  @override
  List<Object?> get props => [];
}

final class SavedMoviesLoading extends SavedMoviesState {
  const SavedMoviesLoading();
}

final class SavedMoviesLoaded extends SavedMoviesState {
  const SavedMoviesLoaded({required this.movies});

  final List<Movie> movies;

  @override
  List<Object?> get props => [movies];
}

final class SavedMoviesNotice extends SavedMoviesState {
  const SavedMoviesNotice({required this.movies, required this.message});

  final List<Movie> movies;
  final String message;

  @override
  List<Object?> get props => [movies, message];
}

final class SavedMoviesEmpty extends SavedMoviesState {
  const SavedMoviesEmpty();
}

final class SavedMoviesError extends SavedMoviesState {
  const SavedMoviesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
