enum WatchlistSyncAction { add, remove }

extension WatchlistSyncActionMapper on WatchlistSyncAction {
  String get dbValue => switch (this) {
    WatchlistSyncAction.add => 'add',
    WatchlistSyncAction.remove => 'remove',
  };

  static WatchlistSyncAction fromDb(String value) {
    return switch (value) {
      'add' => WatchlistSyncAction.add,
      'remove' => WatchlistSyncAction.remove,
      _ => WatchlistSyncAction.add,
    };
  }
}

class WatchlistSyncEntry {
  const WatchlistSyncEntry({
    required this.movieId,
    required this.action,
    required this.queuedAt,
  });

  final int movieId;
  final WatchlistSyncAction action;
  final int queuedAt;

  factory WatchlistSyncEntry.fromDb(Map<String, Object?> row) {
    return WatchlistSyncEntry(
      movieId: row['movie_id'] as int,
      action: WatchlistSyncActionMapper.fromDb(row['action'] as String),
      queuedAt: row['queued_at'] as int,
    );
  }
}
