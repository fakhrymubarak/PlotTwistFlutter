import '../repositories/auth_repository.dart';

/// Use case to complete authentication after user approval.
class CompleteAuth {
  CompleteAuth(this._repository);

  final AuthRepository _repository;

  /// Completes auth with the approved request token.
  Future<void> call(String requestToken) async {
    return _repository.completeAuth(requestToken);
  }
}
