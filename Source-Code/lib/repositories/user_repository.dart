import 'package:sqflite/sqflite.dart';

import '../models/user_account.dart';
import '../storage/app_database.dart';

class DuplicateUserException implements Exception {
  const DuplicateUserException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class UserRepository {
  Future<UserAccount?> findById(String id);
  Future<UserAccount?> findByUsername(String username);
  Future<UserAccount?> findByEmail(String email);
  Future<void> createUser(UserAccount user);
  Future<void> updateUser(UserAccount user);
  Future<List<UserAccount>> fetchAllUsers();
}

class SqliteUserRepository implements UserRepository {
  SqliteUserRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<UserAccount?> findById(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return UserAccount.fromDbMap(rows.first);
  }

  @override
  Future<UserAccount?> findByUsername(String username) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      where: 'LOWER(username) = ?',
      whereArgs: <Object?>[username.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return UserAccount.fromDbMap(rows.first);
  }

  @override
  Future<UserAccount?> findByEmail(String email) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      where: 'LOWER(email) = ?',
      whereArgs: <Object?>[email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return UserAccount.fromDbMap(rows.first);
  }

  @override
  Future<void> createUser(UserAccount user) async {
    final db = await _appDatabase.database;
    try {
      await db.insert(
        AppDatabase.usersTable,
        user.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } on DatabaseException catch (error) {
      final message = error.toString().toLowerCase();
      if (message.contains('unique') || error.isUniqueConstraintError()) {
        if (message.contains('email')) {
          throw const DuplicateUserException(
            'Email address is already registered.',
          );
        }
        throw const DuplicateUserException('Username is already taken.');
      }
      rethrow;
    }
  }

  @override
  Future<void> updateUser(UserAccount user) async {
    final db = await _appDatabase.database;
    try {
      await db.update(
        AppDatabase.usersTable,
        user.toDbMap(),
        where: 'id = ?',
        whereArgs: <Object?>[user.id],
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
    } on DatabaseException catch (error) {
      final message = error.toString().toLowerCase();
      if (message.contains('unique') || error.isUniqueConstraintError()) {
        throw const DuplicateUserException(
          'Email address is already registered.',
        );
      }
      rethrow;
    }
  }

  @override
  Future<List<UserAccount>> fetchAllUsers() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.usersTable,
      orderBy: 'created_at ASC',
    );
    return rows.map(UserAccount.fromDbMap).toList();
  }
}

class InMemoryUserRepository implements UserRepository {
  final List<UserAccount> _users = <UserAccount>[];

  @override
  Future<UserAccount?> findById(String id) async {
    for (final user in _users) {
      if (user.id == id) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<UserAccount?> findByUsername(String username) async {
    final normalized = username.trim().toLowerCase();
    for (final user in _users) {
      if (user.username.toLowerCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<UserAccount?> findByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<void> createUser(UserAccount user) async {
    if (await findByUsername(user.username) != null) {
      throw const DuplicateUserException('Username is already taken.');
    }
    if (await findByEmail(user.email) != null) {
      throw const DuplicateUserException(
        'Email address is already registered.',
      );
    }
    _users.add(user);
  }

  @override
  Future<void> updateUser(UserAccount user) async {
    final existingByEmail = await findByEmail(user.email);
    if (existingByEmail != null && existingByEmail.id != user.id) {
      throw const DuplicateUserException(
        'Email address is already registered.',
      );
    }

    final index = _users.indexWhere((UserAccount u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
    }
  }

  @override
  Future<List<UserAccount>> fetchAllUsers() async {
    return List<UserAccount>.unmodifiable(_users);
  }
}
