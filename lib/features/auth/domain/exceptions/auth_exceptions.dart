class AuthDeniedException implements Exception {
  const AuthDeniedException([this.message = 'Login was cancelled.']);

  final String message;

  @override
  String toString() => message;
}
