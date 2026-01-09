import 'package:dio/dio.dart';

import '../../domain/exceptions/auth_exceptions.dart';

/// Remote data source for TMDB authentication endpoints.
class AuthRemoteDataSource {
  AuthRemoteDataSource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  /// Creates a new request token for authentication.
  /// Returns the request token string.
  Future<String> createRequestToken() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/authentication/token/new',
    );
    final data = response.data;
    if (data == null || data['success'] != true) {
      throw Exception('Failed to create request token');
    }
    return data['request_token'] as String;
  }

  /// Creates a session from an approved request token.
  /// Returns the session ID.
  Future<String> createSession(String requestToken) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/authentication/session/new',
        data: {'request_token': requestToken},
      );
      final data = response.data;
      if (data == null || data['success'] != true) {
        throw Exception('Failed to create session');
      }
      return data['session_id'] as String;
    } on DioException catch (error) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final statusCode = data['status_code'];
        final statusMessage = data['status_message']?.toString().toLowerCase();
        if (statusCode == 17 ||
            (statusMessage != null && statusMessage.contains('denied'))) {
          throw const AuthDeniedException();
        }
      }
      rethrow;
    }
  }

  /// Fetches account details using a session ID.
  /// Returns the account ID.
  Future<int> getAccountDetails(String sessionId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/account',
      queryParameters: {'session_id': sessionId},
    );
    final data = response.data;
    if (data == null || data['id'] == null) {
      throw Exception('Failed to get account details');
    }
    return data['id'] as int;
  }

  /// Deletes the current session.
  Future<void> deleteSession(String sessionId) async {
    await _dio.delete<Map<String, dynamic>>(
      '/authentication/session',
      data: {'session_id': sessionId},
    );
  }
}
