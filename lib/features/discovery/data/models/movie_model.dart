import '../../domain/entities/movie.dart';

class MovieModel extends Movie {
  const MovieModel({
    required super.id,
    required super.title,
    required super.posterPath,
    super.overview = '',
    super.voteAverage = 0,
    super.voteCount = 0,
    super.genreIds = const [],
    super.releaseDate,
  });

  factory MovieModel.fromEntity(Movie movie) {
    return MovieModel(
      id: movie.id,
      title: movie.title,
      posterPath: movie.posterPath,
      overview: movie.overview,
      voteAverage: movie.voteAverage,
      voteCount: movie.voteCount,
      genreIds: movie.genreIds,
      releaseDate: movie.releaseDate,
    );
  }

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as int,
      title:
          (json['title'] as String?) ??
          (json['original_title'] as String?) ??
          '',
      posterPath: json['poster_path'] as String?,
      overview: (json['overview'] as String?) ?? '',
      voteAverage: _asDouble(json['vote_average']),
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      genreIds: _parseGenreIds(json['genre_ids']),
      releaseDate: json['release_date'] as String?,
    );
  }

  factory MovieModel.fromDb(Map<String, dynamic> map) {
    return MovieModel(
      id: map['id'] as int,
      title: map['title'] as String? ?? '',
      posterPath: map['poster_path'] as String?,
      overview: map['overview'] as String? ?? '',
      voteAverage: _asDouble(map['vote_average']),
      voteCount: (map['vote_count'] as num?)?.toInt() ?? 0,
      genreIds: _parseGenreIds(map['genre_ids']),
      releaseDate: map['release_date'] as String?,
    );
  }

  Map<String, dynamic> toDb({required MovieStatus status}) {
    return {
      'id': id,
      'title': title,
      'poster_path': posterPath,
      'overview': overview,
      'vote_average': voteAverage,
      'vote_count': voteCount,
      'genre_ids': genreIds.join(','),
      'release_date': releaseDate,
      'status': status.name,
      'interacted_at': DateTime.now().millisecondsSinceEpoch,
    };
  }

  static double _asDouble(Object? value) {
    if (value == null) {
      return 0;
    }
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }

  static List<int> _parseGenreIds(Object? value) {
    if (value is List) {
      return value.map((item) => (item as num).toInt()).toList();
    }
    if (value is String && value.isNotEmpty) {
      return value
          .split(',')
          .map((item) => int.tryParse(item.trim()) ?? 0)
          .where((id) => id > 0)
          .toList();
    }
    return const [];
  }
}
