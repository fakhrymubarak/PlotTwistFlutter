/// Auth-related configuration constants.
class AuthConfig {
  /// URL scheme for deep links.
  static const String scheme = 'plottwist';

  /// Path for auth callback deep link.
  static const String callbackPath = '/auth/callback';

  /// Full callback URI for TMDB redirect.
  static String get callbackUri => '$scheme:/$callbackPath';

  /// Builds the TMDB authentication URL with redirect.
  static String tmdbAuthenticateUrl(String requestToken) {
    final redirectTo = Uri.encodeComponent(callbackUri);
    return 'https://www.themoviedb.org/authenticate/$requestToken?redirect_to=$redirectTo';
  }
}
