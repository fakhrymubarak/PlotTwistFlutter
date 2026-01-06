import 'package:equatable/equatable.dart';

import 'movie.dart';

class UnseenMoviesPage extends Equatable {
  const UnseenMoviesPage({
    required this.page,
    required this.movies,
  });

  final int page;
  final List<Movie> movies;

  @override
  List<Object?> get props => [page, movies];
}
