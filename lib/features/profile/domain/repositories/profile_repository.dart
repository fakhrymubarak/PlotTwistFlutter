import '../entities/account_profile.dart';

abstract class ProfileRepository {
  Future<AccountProfile> getProfile();
}
