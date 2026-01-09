import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({Database? database}) : _database = database;

  static const String databaseName = 'plottwist.db';
  static const int databaseVersion = 2;
  static const String moviesTable = 'movies';
  static const String savedMoviesTable = 'saved_movies';
  static const String watchedMoviesTable = 'watched_movies';
  static const String discardedMoviesTable = 'discarded_movies';
  static const String genresTable = 'genres';
  static const String watchlistSyncTable = 'watchlist_sync_queue';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }
    final db = await _open();
    _database = db;
    return db;
  }

  Future<Database> _open() async {
    final directory = await getApplicationDocumentsDirectory();
    final dbPath = path.join(directory.path, databaseName);
    return openDatabase(
      dbPath,
      version: databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onDowngrade: onDatabaseDowngradeDelete,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $moviesTable (
        id INTEGER PRIMARY KEY,
        title TEXT,
        poster_path TEXT,
        overview TEXT,
        vote_average REAL,
        vote_count INTEGER,
        genre_ids TEXT,
        release_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $savedMoviesTable (
        movie_id INTEGER PRIMARY KEY REFERENCES $moviesTable(id),
        saved_at INTEGER,
        custom_sort_index INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $watchedMoviesTable (
        movie_id INTEGER PRIMARY KEY REFERENCES $moviesTable(id),
        watched_at INTEGER,
        custom_sort_index INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $discardedMoviesTable (
        movie_id INTEGER PRIMARY KEY REFERENCES $moviesTable(id),
        discarded_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE $genresTable (
        id INTEGER PRIMARY KEY,
        name TEXT,
        updated_at INTEGER
      )
    ''');

    await _createWatchlistSyncTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createWatchlistSyncTable(db);
    }
  }

  Future<void> _createWatchlistSyncTable(Database db) async {
    await db.execute('''
      CREATE TABLE $watchlistSyncTable (
        movie_id INTEGER PRIMARY KEY,
        action TEXT NOT NULL,
        queued_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(savedMoviesTable);
      await txn.delete(watchedMoviesTable);
      await txn.delete(discardedMoviesTable);
      await txn.delete(watchlistSyncTable);
      await txn.delete(genresTable);
      await txn.delete(moviesTable);
    });
  }
}
