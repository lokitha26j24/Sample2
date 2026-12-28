import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({String? databasePath, DatabaseFactory? databaseFactory})
    : _databasePath = databasePath,
      _databaseFactory = databaseFactory;

  static const String _defaultDbName = 'servora.db';
  static const int _schemaVersion = 4;
  static const String usersTable = 'users';
  static const String sessionsTable = 'sessions';
  static const String applicationsTable = 'applications';
  static const String communityPostsTable = 'community_posts';

  final String? _databasePath;
  final DatabaseFactory? _databaseFactory;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final factory = _databaseFactory ?? databaseFactory;
    final path =
        _databasePath ??
        p.join(await factory.getDatabasesPath(), _defaultDbName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _schemaVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $usersTable (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        username TEXT NOT NULL COLLATE NOCASE UNIQUE,
        email TEXT NOT NULL COLLATE NOCASE UNIQUE,
        phone TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await _createSessionsTable(db);
    await _createApplicationsTable(db);
    await _createCommunityPostsTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSessionsTable(db);
    }
    if (oldVersion < 3) {
      await _createApplicationsTable(db);
    }
    if (oldVersion < 4) {
      await _createCommunityPostsTable(db);
    }
  }

  Future<void> _createCommunityPostsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $communityPostsTable (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author_name TEXT NOT NULL,
        author_id TEXT NOT NULL,
        category TEXT NOT NULL,
        summary TEXT NOT NULL,
        body TEXT NOT NULL,
        posted_at TEXT NOT NULL,
        likes_count INTEGER NOT NULL DEFAULT 0,
        replies_count INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _createApplicationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $applicationsTable (
        id TEXT PRIMARY KEY,
        service_id TEXT NOT NULL,
        service_title TEXT NOT NULL,
        category TEXT NOT NULL,
        applicant_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        notes TEXT NOT NULL,
        status TEXT NOT NULL,
        submitted_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createSessionsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $sessionsTable (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        token TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
