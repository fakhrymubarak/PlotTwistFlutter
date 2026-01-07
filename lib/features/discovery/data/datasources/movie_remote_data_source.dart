import '../models/movie_model.dart';
import '../models/genre_model.dart';

abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> discoverMovies({required int page});
  Future<List<GenreModel>> fetchGenres();
}
