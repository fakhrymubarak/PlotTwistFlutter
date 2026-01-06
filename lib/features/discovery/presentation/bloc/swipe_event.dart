import 'package:equatable/equatable.dart';

import '../../domain/entities/movie.dart';

sealed class SwipeEvent extends Equatable {
  const SwipeEvent();

  @override
  List<Object?> get props => [];
}

final class LoadMoviesRequested extends SwipeEvent {
  const LoadMoviesRequested({required this.page});

  final int page;

  @override
  List<Object?> get props => [page];
}

final class LoadMoreRequested extends SwipeEvent {
  const LoadMoreRequested({required this.page});

  final int page;

  @override
  List<Object?> get props => [page];
}

final class SwipeRight extends SwipeEvent {
  const SwipeRight({required this.movie});

  final Movie movie;

  @override
  List<Object?> get props => [movie];
}

final class SwipeLeft extends SwipeEvent {
  const SwipeLeft({required this.movie});

  final Movie movie;

  @override
  List<Object?> get props => [movie];
}
