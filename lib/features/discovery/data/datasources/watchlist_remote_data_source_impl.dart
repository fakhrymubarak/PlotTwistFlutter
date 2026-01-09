import 'package:dio/dio.dart';

import '../models/movie_model.dart';
import 'watchlist_remote_data_source.dart';

class WatchlistRemoteDataSourceImpl implements WatchlistRemoteDataSource {
  WatchlistRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<MovieModel>> fetchWatchlistMovies({
    required int accountId,
    required String sessionId,
  }) async {
    final movies = <MovieModel>[];
    var page = 1;

    while (true) {
      final response = await _dio.get<Map<String, dynamic>>(
        '/account/$accountId/watchlist/movies',
        queryParameters: {
          'session_id': sessionId,
          'language': 'en-US',
          'sort_by': 'created_at.desc',
          'page': page,
        },
      );

      final data = response.data;
      if (data == null) {
        break;
      }

      final results = data['results'];
      if (results is! List) {
        break;
      }

      movies.addAll(
        results.whereType<Map<String, dynamic>>().map(MovieModel.fromJson),
      );

      final totalPages = data['total_pages'];
      if (totalPages is int && page >= totalPages) {
        break;
      }
      if (results.isEmpty) {
        break;
      }
      page += 1;
    }

    return movies;
  }

  @override
  Future<void> updateWatchlist({
    required int accountId,
    required String sessionId,
    required int movieId,
    required bool shouldWatchlist,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/account/$accountId/watchlist',
      queryParameters: {'session_id': sessionId},
      data: {
        'media_type': 'movie',
        'media_id': movieId,
        'watchlist': shouldWatchlist,
      },
    );
  }
}
