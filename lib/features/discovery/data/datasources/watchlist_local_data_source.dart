import '../models/watchlist_sync_entry.dart';

abstract class WatchlistLocalDataSource {
  Future<void> upsertPendingAction({
    required int movieId,
    required WatchlistSyncAction action,
  });
  Future<List<WatchlistSyncEntry>> fetchPendingActions();
  Future<Set<int>> fetchPendingRemovalIds();
  Future<void> deletePendingAction(int movieId);
}
