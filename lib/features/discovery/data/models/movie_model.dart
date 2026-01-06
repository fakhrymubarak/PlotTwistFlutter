import '../../domain/entities/movie.dart';

class MovieModel extends Movie {
  const MovieModel({
    required super.id,
    required super.title,
    required super.posterPath,
    required super.overview,
  });

  factory MovieModel.fromEntity(Movie movie) {
    return MovieModel(
      id: movie.id,
      title: movie.title,
      posterPath: movie.posterPath,
      overview: movie.overview,
    );
  }

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? (json['original_title'] as String?) ?? '',
      posterPath: json['poster_path'] as String?,
      overview: (json['overview'] as String?) ?? '',
    );
  }

  factory MovieModel.fromDb(Map<String, dynamic> map) {
    return MovieModel(
      id: map['id'] as int,
      title: map['title'] as String? ?? '',
      posterPath: map['poster_path'] as String?,
      overview: map['overview'] as String? ?? '',
    );
  }

  Map<String, dynamic> toDb({required MovieStatus status}) {
    return {
      'id': id,
      'title': title,
      'poster_path': posterPath,
      'overview': overview,
      'status': status.name,
      'interacted_at': DateTime.now().millisecondsSinceEpoch,
    };
  }
}
