import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/auth/domain/repositories/auth_repository.dart';
import 'package:plot_twist/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:plot_twist/features/profile/data/models/account_profile_model.dart';
import 'package:plot_twist/features/profile/data/repositories/profile_repository_impl.dart';

class MockProfileRemoteDataSource extends Mock
    implements ProfileRemoteDataSource {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockProfileRemoteDataSource remoteDataSource;
  late MockAuthRepository authRepository;
  late ProfileRepositoryImpl repository;

  setUp(() {
    remoteDataSource = MockProfileRemoteDataSource();
    authRepository = MockAuthRepository();
    repository = ProfileRepositoryImpl(
      remoteDataSource: remoteDataSource,
      authRepository: authRepository,
    );
  });

  test('throws when session id is missing', () async {
    when(() => authRepository.getSessionId()).thenAnswer((_) async => null);

    expect(repository.getProfile, throwsA(isA<StateError>()));
    verify(() => authRepository.getSessionId()).called(1);
    verifyNever(
      () => remoteDataSource.fetchProfile(sessionId: any(named: 'sessionId')),
    );
  });

  test('returns profile when session id is present', () async {
    when(
      () => authRepository.getSessionId(),
    ).thenAnswer((_) async => 'session');
    when(() => remoteDataSource.fetchProfile(sessionId: 'session')).thenAnswer(
      (_) async => const AccountProfileModel(
        id: 1,
        username: 'tester',
        name: 'Tester',
        avatarPath: '/avatar.png',
      ),
    );

    final profile = await repository.getProfile();

    expect(profile.id, 1);
    expect(profile.username, 'tester');
    expect(profile.name, 'Tester');
    expect(profile.avatarPath, '/avatar.png');
    verify(() => authRepository.getSessionId()).called(1);
    verify(() => remoteDataSource.fetchProfile(sessionId: 'session')).called(1);
  });
}
