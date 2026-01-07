import 'package:equatable/equatable.dart';

enum MovieStatus {
  saved,
  discarded,
}

class Movie extends Equatable {
  const Movie({
    required this.id,
    required this.title,
    required this.posterPath,
    this.overview = '',
    this.voteAverage = 0,
    this.voteCount = 0,
    this.genreIds = const [],
    this.releaseDate,
  });

  final int id;
  final String title;
  final String? posterPath;
  final String overview;
  final double voteAverage;
  final int voteCount;
  final List<int> genreIds;
  final String? releaseDate;

  @override
  List<Object?> get props => [
        id,
        title,
        posterPath,
        overview,
        voteAverage,
        voteCount,
        genreIds,
        releaseDate,
      ];
}
