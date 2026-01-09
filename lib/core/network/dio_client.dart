import 'package:dio/dio.dart';

import '../config/tmdb_config.dart';

class DioClient {
  DioClient({Dio? dio}) : _dio = dio ?? _buildDio();

  final Dio _dio;

  Dio get instance => _dio;

  static Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: TmdbConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    if (TmdbConfig.enableNetworkLogging) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
        ),
      );
    }
    return dio;
  }
}
