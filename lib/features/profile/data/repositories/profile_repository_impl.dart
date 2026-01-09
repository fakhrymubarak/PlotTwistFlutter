import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/account_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required ProfileRemoteDataSource remoteDataSource,
    required AuthRepository authRepository,
  }) : _remoteDataSource = remoteDataSource,
       _authRepository = authRepository;

  final ProfileRemoteDataSource _remoteDataSource;
  final AuthRepository _authRepository;

  @override
  Future<AccountProfile> getProfile() async {
    final sessionId = await _authRepository.getSessionId();
    if (sessionId == null || sessionId.isEmpty) {
      throw StateError('Missing TMDB session.');
    }
    return _remoteDataSource.fetchProfile(sessionId: sessionId);
  }
}
