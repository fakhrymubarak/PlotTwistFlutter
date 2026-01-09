import '../repositories/auth_repository.dart';

/// Use case to check if the user is currently authenticated.
class CheckAuthStatus {
  CheckAuthStatus(this._repository);

  final AuthRepository _repository;

  /// Returns true if user has a valid session.
  Future<bool> call() async {
    return _repository.isLoggedIn();
  }
}
