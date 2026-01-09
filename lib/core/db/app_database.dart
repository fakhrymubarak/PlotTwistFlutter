import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({Database? database}) : _database = database;

  static const String databaseName = 'plottwist.db';
  static const int databaseVersion = 2;
  static const String moviesTable = 'movies';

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
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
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
        release_date TEXT,
        status TEXT,
        interacted_at INTEGER
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE $moviesTable ADD COLUMN vote_average REAL');
      await db.execute(
        'ALTER TABLE $moviesTable ADD COLUMN vote_count INTEGER',
      );
      await db.execute('ALTER TABLE $moviesTable ADD COLUMN genre_ids TEXT');
      await db.execute('ALTER TABLE $moviesTable ADD COLUMN release_date TEXT');
    }
  }
}
