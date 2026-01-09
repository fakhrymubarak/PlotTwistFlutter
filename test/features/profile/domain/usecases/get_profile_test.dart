import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plot_twist/features/profile/domain/entities/account_profile.dart';
import 'package:plot_twist/features/profile/domain/repositories/profile_repository.dart';
import 'package:plot_twist/features/profile/domain/usecases/get_profile.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockProfileRepository repository;
  late GetProfile usecase;

  setUp(() {
    repository = MockProfileRepository();
    usecase = GetProfile(repository);
  });

  test('delegates to repository', () async {
    const profile = AccountProfile(id: 1, username: 'tester');
    when(() => repository.getProfile()).thenAnswer((_) async => profile);

    final result = await usecase();

    expect(result, profile);
    verify(() => repository.getProfile()).called(1);
  });
}
