import 'package:sqflite/sqflite.dart';

import '../../../../core/db/app_database.dart';
import '../models/watchlist_sync_entry.dart';
import 'watchlist_local_data_source.dart';

class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  WatchlistLocalDataSourceImpl(this.database);

  final AppDatabase database;

  @override
  Future<void> upsertPendingAction({
    required int movieId,
    required WatchlistSyncAction action,
  }) async {
    final db = await database.database;
    await db.insert(AppDatabase.watchlistSyncTable, {
      'movie_id': movieId,
      'action': action.dbValue,
      'queued_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<WatchlistSyncEntry>> fetchPendingActions() async {
    final db = await database.database;
    final rows = await db.query(
      AppDatabase.watchlistSyncTable,
      orderBy: 'queued_at ASC',
    );
    return rows.map(WatchlistSyncEntry.fromDb).toList();
  }

  @override
  Future<Set<int>> fetchPendingRemovalIds() async {
    final db = await database.database;
    final rows = await db.query(
      AppDatabase.watchlistSyncTable,
      columns: ['movie_id'],
      where: 'action = ?',
      whereArgs: [WatchlistSyncAction.remove.dbValue],
    );
    return rows.map((row) => row['movie_id'] as int).toSet();
  }

  @override
  Future<void> deletePendingAction(int movieId) async {
    final db = await database.database;
    await db.delete(
      AppDatabase.watchlistSyncTable,
      where: 'movie_id = ?',
      whereArgs: [movieId],
    );
  }
}
