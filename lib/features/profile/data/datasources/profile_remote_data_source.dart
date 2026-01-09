import '../models/account_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<AccountProfileModel> fetchProfile({required String sessionId});
}
