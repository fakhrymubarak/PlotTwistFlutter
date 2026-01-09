import '../repositories/auth_repository.dart';

/// Use case to start the authentication flow.
/// Returns request token and TMDB auth URL.
class StartAuth {
  StartAuth(this._repository);

  final AuthRepository _repository;

  /// Starts auth and returns the request token.
  Future<String> call() async {
    return _repository.startAuth();
  }
}
