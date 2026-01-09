import 'package:sqflite/sqflite.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/entities/movie.dart';
import '../models/movie_model.dart';
import 'movie_local_data_source.dart';

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  MovieLocalDataSourceImpl(this.database);

  final AppDatabase database;

  @override
  Future<Set<int>> fetchSeenMovieIds() async {
    final db = await database.database;
    final rows = await db.query(AppDatabase.moviesTable, columns: ['id']);
    return rows.map((row) => row['id'] as int).toSet();
  }

  @override
  Future<List<MovieModel>> fetchSavedMovies() async {
    final db = await database.database;
    final rows = await db.query(
      AppDatabase.moviesTable,
      where: 'status = ?',
      whereArgs: [MovieStatus.saved.name],
      orderBy: 'interacted_at DESC',
    );
    return rows.map(MovieModel.fromDb).toList();
  }

  @override
  Future<List<MovieModel>> fetchWatchedMovies() async {
    final db = await database.database;
    final rows = await db.query(
      AppDatabase.moviesTable,
      where: 'status = ?',
      whereArgs: [MovieStatus.watched.name],
      orderBy: 'interacted_at DESC',
    );
    return rows.map(MovieModel.fromDb).toList();
  }

  @override
  Future<void> saveMovieInteraction({
    required MovieModel movie,
    required MovieStatus status,
  }) async {
    final db = await database.database;
    await db.insert(
      AppDatabase.moviesTable,
      movie.toDb(status: status),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteMovieById(int id) async {
    final db = await database.database;
    await db.delete(AppDatabase.moviesTable, where: 'id = ?', whereArgs: [id]);
  }
}
