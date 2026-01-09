import 'package:sqflite/sqflite.dart';

import '../../../../core/db/app_database.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import 'movie_local_data_source.dart';

class MovieLocalDataSourceImpl implements MovieLocalDataSource {
  MovieLocalDataSourceImpl(this.database);

  final AppDatabase database;

  @override
  Future<Set<int>> fetchSeenMovieIds() async {
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT movie_id FROM ${AppDatabase.savedMoviesTable}
      UNION
      SELECT movie_id FROM ${AppDatabase.watchedMoviesTable}
      UNION
      SELECT movie_id FROM ${AppDatabase.discardedMoviesTable}
    ''');
    return rows.map((row) => row['movie_id'] as int).toSet();
  }

  @override
  Future<void> saveMovie(MovieModel movie) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await _upsertMovie(txn, movie);
      final nextIndex = await _nextCustomIndex(
        txn,
        AppDatabase.savedMoviesTable,
      );
      await txn.insert(AppDatabase.savedMoviesTable, {
        'movie_id': movie.id,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
        'custom_sort_index': nextIndex,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  @override
  Future<void> saveMovieIfMissing(MovieModel movie) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await _upsertMovie(txn, movie);
      final nextIndex = await _nextCustomIndex(
        txn,
        AppDatabase.savedMoviesTable,
      );
      await txn.insert(AppDatabase.savedMoviesTable, {
        'movie_id': movie.id,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
        'custom_sort_index': nextIndex,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }

  @override
  Future<void> discardMovie(MovieModel movie) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await _upsertMovie(txn, movie);
      await txn.insert(
        AppDatabase.discardedMoviesTable,
        {
          'movie_id': movie.id,
          'discarded_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<void> moveSavedToWatched(MovieModel movie) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await _upsertMovie(txn, movie);
      await txn.delete(
        AppDatabase.savedMoviesTable,
        where: 'movie_id = ?',
        whereArgs: [movie.id],
      );
      final nextIndex = await _nextCustomIndex(
        txn,
        AppDatabase.watchedMoviesTable,
      );
      await txn.insert(
        AppDatabase.watchedMoviesTable,
        {
          'movie_id': movie.id,
          'watched_at': DateTime.now().millisecondsSinceEpoch,
          'custom_sort_index': nextIndex,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  @override
  Future<void> moveWatchedToSaved(MovieModel movie) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await _upsertMovie(txn, movie);
      await txn.delete(
        AppDatabase.watchedMoviesTable,
        where: 'movie_id = ?',
        whereArgs: [movie.id],
      );
      final nextIndex = await _nextCustomIndex(
        txn,
        AppDatabase.savedMoviesTable,
      );
      await txn.insert(AppDatabase.savedMoviesTable, {
        'movie_id': movie.id,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
        'custom_sort_index': nextIndex,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  @override
  Future<List<MovieModel>> fetchSavedMovies({
    required bool sortByCustomOrder,
  }) async {
    final db = await database.database;
    final orderBy = sortByCustomOrder
        ? 's.custom_sort_index ASC'
        : 's.saved_at DESC';
    final rows = await db.rawQuery('''
      SELECT m.* FROM ${AppDatabase.savedMoviesTable} s
      INNER JOIN ${AppDatabase.moviesTable} m ON s.movie_id = m.id
      ORDER BY $orderBy
    ''');
    return rows.map(MovieModel.fromDb).toList();
  }

  @override
  Future<List<MovieModel>> fetchWatchedMovies({
    required bool sortByCustomOrder,
  }) async {
    final db = await database.database;
    final orderBy = sortByCustomOrder
        ? 'w.custom_sort_index ASC'
        : 'w.watched_at DESC';
    final rows = await db.rawQuery('''
      SELECT m.* FROM ${AppDatabase.watchedMoviesTable} w
      INNER JOIN ${AppDatabase.moviesTable} m ON w.movie_id = m.id
      ORDER BY $orderBy
    ''');
    return rows.map(MovieModel.fromDb).toList();
  }

  @override
  Future<void> deleteSavedMovieById(int id) async {
    final db = await database.database;
    await db.delete(
      AppDatabase.savedMoviesTable,
      where: 'movie_id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> updateSavedOrder(List<int> orderedIds) async {
    final db = await database.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var index = 0; index < orderedIds.length; index += 1) {
        batch.update(
          AppDatabase.savedMoviesTable,
          {'custom_sort_index': index},
          where: 'movie_id = ?',
          whereArgs: [orderedIds[index]],
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<void> updateWatchedOrder(List<int> orderedIds) async {
    final db = await database.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (var index = 0; index < orderedIds.length; index += 1) {
        batch.update(
          AppDatabase.watchedMoviesTable,
          {'custom_sort_index': index},
          where: 'movie_id = ?',
          whereArgs: [orderedIds[index]],
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<List<GenreModel>> fetchGenres() async {
    final db = await database.database;
    final rows = await db.query(AppDatabase.genresTable);
    return rows.map(GenreModel.fromDb).toList();
  }

  @override
  Future<int?> fetchGenresUpdatedAt() async {
    final db = await database.database;
    final rows = await db.rawQuery(
      'SELECT MAX(updated_at) as updated_at FROM ${AppDatabase.genresTable}',
    );
    if (rows.isEmpty) {
      return null;
    }
    return rows.first['updated_at'] as int?;
  }

  @override
  Future<void> upsertGenres({
    required List<GenreModel> genres,
    required int updatedAt,
  }) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await txn.delete(AppDatabase.genresTable);
      final batch = txn.batch();
      for (final genre in genres) {
        batch.insert(
          AppDatabase.genresTable,
          genre.toDb(updatedAt: updatedAt),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> _upsertMovie(DatabaseExecutor executor, MovieModel movie) {
    return executor.insert(
      AppDatabase.moviesTable,
      movie.toDb(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> _nextCustomIndex(DatabaseExecutor executor, String table) async {
    final rows = await executor.rawQuery(
      'SELECT MAX(custom_sort_index) as max_index FROM $table',
    );
    final maxIndex = rows.first['max_index'] as int?;
    return (maxIndex ?? -1) + 1;
  }
}
