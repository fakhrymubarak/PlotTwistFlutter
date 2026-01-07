import '../repositories/movie_repository.dart';

class DeleteSavedMovie {
  const DeleteSavedMovie(this.repository);

  final MovieRepository repository;

  Future<void> call({required int id}) {
    return repository.deleteSavedMovie(id: id);
  }
}
