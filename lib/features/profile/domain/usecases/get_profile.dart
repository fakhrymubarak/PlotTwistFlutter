import '../entities/account_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfile {
  const GetProfile(this.repository);

  final ProfileRepository repository;

  Future<AccountProfile> call() {
    return repository.getProfile();
  }
}
