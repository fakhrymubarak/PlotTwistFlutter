import '../repositories/auth_repository.dart';

/// Use case to log out the user.
class Logout {
  Logout(this._repository);

  final AuthRepository _repository;

  /// Logs out by deleting session and clearing local data.
  Future<void> call() async {
    return _repository.logout();
  }
}
