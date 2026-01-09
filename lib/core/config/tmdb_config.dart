import 'package:flutter_dotenv/flutter_dotenv.dart';

class TmdbConfig {
  static String get apiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  static String get readAccessToken =>
      dotenv.env['TMDB_READ_ACCESS_TOKEN'] ?? '';
  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  static bool get enableNetworkLogging =>
      _parseBool(dotenv.env['TMDB_LOG_NETWORK']);
  static bool get enableAliceInspector =>
      _parseBool(dotenv.env['TMDB_ENABLE_ALICE']);
  static int get genreCacheDays =>
      _parseInt(dotenv.env['TMDB_GENRE_CACHE_DAYS'], fallback: 7);

  static bool _parseBool(String? value) {
    if (value == null) {
      return false;
    }
    return value.toLowerCase() == 'true';
  }

  static int _parseInt(String? value, {required int fallback}) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null) {
      return fallback;
    }
    return parsed;
  }
}
