import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({Database? database}) : _database = database;

  static const String databaseName = 'plottwist.db';
  static const int databaseVersion = 1;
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
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $moviesTable (
        id INTEGER PRIMARY KEY,
        title TEXT,
        poster_path TEXT,
        overview TEXT,
        status TEXT,
        interacted_at INTEGER
      )
    ''');
  }
}
