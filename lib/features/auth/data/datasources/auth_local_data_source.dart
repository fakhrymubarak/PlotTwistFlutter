import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Local data source for secure auth credential storage.
class AuthLocalDataSource {
  AuthLocalDataSource({required FlutterSecureStorage secureStorage})
    : _secureStorage = secureStorage;

  final FlutterSecureStorage _secureStorage;

  static const _sessionIdKey = 'session_id';
  static const _accountIdKey = 'account_id';
  static const _requestTokenKey = 'request_token';

  /// Saves the session credentials securely.
  Future<void> saveSession({
    required String sessionId,
    required int accountId,
  }) async {
    await _secureStorage.write(key: _sessionIdKey, value: sessionId);
    await _secureStorage.write(key: _accountIdKey, value: accountId.toString());
  }

  /// Retrieves the stored session ID, or null if not logged in.
  Future<String?> getSessionId() async {
    return _secureStorage.read(key: _sessionIdKey);
  }

  /// Retrieves the stored account ID, or null if not logged in.
  Future<int?> getAccountId() async {
    final value = await _secureStorage.read(key: _accountIdKey);
    if (value == null) return null;
    return int.tryParse(value);
  }

  /// Clears all stored session data.
  Future<void> clearSession() async {
    await _secureStorage.delete(key: _sessionIdKey);
    await _secureStorage.delete(key: _accountIdKey);
    await _secureStorage.delete(key: _requestTokenKey);
  }

  /// Temporarily stores the request token during auth flow.
  Future<void> saveRequestToken(String token) async {
    await _secureStorage.write(key: _requestTokenKey, value: token);
  }

  /// Retrieves the pending request token.
  Future<String?> getRequestToken() async {
    return _secureStorage.read(key: _requestTokenKey);
  }

  /// Clears the pending request token.
  Future<void> clearRequestToken() async {
    await _secureStorage.delete(key: _requestTokenKey);
  }
}
