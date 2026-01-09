import 'package:dio/dio.dart';

import '../models/genre_model.dart';
import '../models/movie_model.dart';
import 'movie_remote_data_source.dart';

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  MovieRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<MovieModel>> discoverMovies({required int page}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/discover/movie',
      queryParameters: {
        'include_adult': false,
        'include_video': false,
        'language': 'en-US',
        'page': page,
        'sort_by': 'popularity.desc',
      },
    );

    final data = response.data;
    if (data == null) {
      return [];
    }

    final results = data['results'];
    if (results is! List) {
      return [];
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(MovieModel.fromJson)
        .toList();
  }

  @override
  Future<List<GenreModel>> fetchGenres() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/genre/movie/list',
      queryParameters: {'language': 'en-US'},
    );

    final data = response.data;
    if (data == null) {
      return [];
    }

    final results = data['genres'];
    if (results is! List) {
      return [];
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(GenreModel.fromJson)
        .toList();
  }
}
