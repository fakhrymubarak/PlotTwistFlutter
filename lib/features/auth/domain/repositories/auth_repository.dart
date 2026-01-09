/// Abstract repository interface for authentication operations.
abstract class AuthRepository {
  /// Starts the authentication flow by creating a request token.
  /// Returns the request token to be used for TMDB redirect.
  Future<String> startAuth();

  /// Completes authentication after user approval.
  /// Creates a session and fetches account details.
  Future<void> completeAuth(String requestToken);

  /// Logs out the user by deleting the session.
  Future<void> logout();

  /// Checks if the user is currently logged in.
  Future<bool> isLoggedIn();

  /// Returns the stored account ID, or null if not logged in.
  Future<int?> getAccountId();

  /// Returns the stored session ID, or null if not logged in.
  Future<String?> getSessionId();

  /// Returns any pending request token from an incomplete auth flow.
  Future<String?> getPendingRequestToken();

  /// Clears any pending request token (e.g., when user denies approval).
  Future<void> clearPendingRequestToken();
}
