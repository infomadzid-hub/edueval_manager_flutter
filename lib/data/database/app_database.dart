import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Thin wrapper around the sqflite database instance and schema.
///
/// This is the ONLY place raw SQL lives — everything above this talks to
/// [AssessmentRepositoryImpl] instead.
class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  static const String dbName = 'edueval_manager.db';
  static const int dbVersion = 1;
  static const String assessmentsTable = 'assessments';

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, dbName);
    return openDatabase(
      path,
      version: dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $assessmentsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        subject TEXT NOT NULL,
        group_name TEXT NOT NULL,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        grading_scale INTEGER NOT NULL,
        coefficient REAL NOT NULL,
        description TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }
}
