import 'package:dio/dio.dart';

import '../config/tmdb_config.dart';

class DioClient {
  DioClient({Dio? dio}) : _dio = dio ?? _buildDio();

  final Dio _dio;

  Dio get instance => _dio;

  static Dio _buildDio() {
    return Dio(
      BaseOptions(
        baseUrl: TmdbConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }
}
