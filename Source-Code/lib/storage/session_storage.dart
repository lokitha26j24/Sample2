import 'package:sqflite/sqflite.dart';

import 'app_database.dart';

class SessionRecord {
  const SessionRecord({
    required this.userId,
    required this.token,
    required this.createdAt,
  });

  final String userId;
  final String token;
  final DateTime createdAt;
}

abstract class SessionStorage {
  Future<void> saveSession({required String userId, required String token});
  Future<SessionRecord?> readSession();
  Future<void> clearSession();
}

class InMemorySessionStorage implements SessionStorage {
  SessionRecord? _session;

  @override
  Future<void> saveSession({
    required String userId,
    required String token,
  }) async {
    _session = SessionRecord(
      userId: userId,
      token: token,
      createdAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<SessionRecord?> readSession() async => _session;

  @override
  Future<void> clearSession() async {
    _session = null;
  }
}

class SqliteSessionStorage implements SessionStorage {
  SqliteSessionStorage(this._appDatabase);

  static const String _activeSessionId = 'active';
  final AppDatabase _appDatabase;

  @override
  Future<void> saveSession({
    required String userId,
    required String token,
  }) async {
    final db = await _appDatabase.database;
    await db.insert(AppDatabase.sessionsTable, <String, Object?>{
      'id': _activeSessionId,
      'user_id': userId,
      'token': token,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<SessionRecord?> readSession() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.sessionsTable,
      where: 'id = ?',
      whereArgs: <Object?>[_activeSessionId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }

    final row = rows.first;
    return SessionRecord(
      userId: row['user_id'] as String,
      token: row['token'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  @override
  Future<void> clearSession() async {
    final db = await _appDatabase.database;
    await db.delete(AppDatabase.sessionsTable);
  }
}
