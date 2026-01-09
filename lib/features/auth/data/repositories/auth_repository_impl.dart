import '../../../../core/db/app_database.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../../domain/repositories/auth_repository.dart';

/// Implementation of [AuthRepository] using remote and local data sources.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required AppDatabase database,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _database = database;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final AppDatabase _database;

  @override
  Future<String> startAuth() async {
    final requestToken = await _remoteDataSource.createRequestToken();
    await _localDataSource.saveRequestToken(requestToken);
    return requestToken;
  }

  @override
  Future<void> completeAuth(String requestToken) async {
    final sessionId = await _remoteDataSource.createSession(requestToken);
    final accountId = await _remoteDataSource.getAccountDetails(sessionId);
    await _localDataSource.saveSession(
      sessionId: sessionId,
      accountId: accountId,
    );
    await _localDataSource.clearRequestToken();
  }

  @override
  Future<void> logout() async {
    final sessionId = await _localDataSource.getSessionId();
    if (sessionId != null) {
      try {
        await _remoteDataSource.deleteSession(sessionId);
      } catch (_) {
        // Ignore remote errors during logout
      }
    }
    await _localDataSource.clearSession();
    await _database.clearAllData();
  }

  @override
  Future<bool> isLoggedIn() async {
    final sessionId = await _localDataSource.getSessionId();
    return sessionId != null && sessionId.isNotEmpty;
  }

  @override
  Future<int?> getAccountId() async {
    return _localDataSource.getAccountId();
  }

  @override
  Future<String?> getSessionId() async {
    return _localDataSource.getSessionId();
  }

  @override
  Future<String?> getPendingRequestToken() async {
    return _localDataSource.getRequestToken();
  }

  @override
  Future<void> clearPendingRequestToken() async {
    await _localDataSource.clearRequestToken();
  }
}
