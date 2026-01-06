import 'package:equatable/equatable.dart';

import '../../domain/entities/movie.dart';

sealed class SwipeState extends Equatable {
  const SwipeState();

  @override
  List<Object?> get props => [];
}

final class SwipeLoading extends SwipeState {
  const SwipeLoading();
}

final class SwipeLoaded extends SwipeState {
  const SwipeLoaded({
    required this.movies,
    required this.nextPage,
  });

  final List<Movie> movies;
  final int nextPage;

  @override
  List<Object?> get props => [movies, nextPage];
}

final class SwipeEmpty extends SwipeState {
  const SwipeEmpty();
}

final class SwipeError extends SwipeState {
  const SwipeError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
