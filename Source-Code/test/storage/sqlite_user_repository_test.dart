import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:servora/models/user_account.dart';
import 'package:servora/repositories/user_repository.dart';
import 'package:servora/storage/app_database.dart';
import 'package:servora/utils/password_hasher.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('servora_sqlite_test_');
    dbPath = p.join(tempDir.path, 'servora_test.db');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  UserAccount buildUser({
    String id = 'usr_1',
    String username = 'alex_citizen',
    String email = 'alex@example.com',
    String password = 'StrongPassword1!',
  }) {
    final salt = PasswordHasher.generateSalt();
    return UserAccount(
      id: id,
      fullName: 'Alex Citizen',
      username: username,
      email: email,
      phone: '5551234567',
      passwordSalt: salt,
      passwordHash: PasswordHasher.hashPassword(password, salt),
      createdAt: DateTime.utc(2026, 12, 28, 12, 0),
    );
  }

  test('persists registered user across database close and reopen', () async {
    final db1 = AppDatabase(
      databasePath: dbPath,
      databaseFactory: databaseFactoryFfi,
    );
    final repo1 = SqliteUserRepository(db1);

    final user = buildUser();
    await repo1.createUser(user);

    // Inspect raw SQLite row to confirm plain-text password is never stored.
    final rawRows = await (await db1.database).query(AppDatabase.usersTable);
    expect(rawRows.length, 1);
    expect(rawRows.first['password_hash'], isNot(equals('StrongPassword1!')));
    expect(rawRows.first['password_salt'], user.passwordSalt);

    await db1.close();

    // Reopen database from the same file path to simulate app restart.
    final db2 = AppDatabase(
      databasePath: dbPath,
      databaseFactory: databaseFactoryFfi,
    );
    final repo2 = SqliteUserRepository(db2);

    final reloadedByUsername = await repo2.findByUsername('ALEX_CITIZEN');
    expect(reloadedByUsername, isNotNull);
    expect(reloadedByUsername!.id, user.id);
    expect(reloadedByUsername.email, user.email);
    expect(reloadedByUsername.passwordSalt, user.passwordSalt);
    expect(reloadedByUsername.passwordHash, user.passwordHash);

    final reloadedByEmail = await repo2.findByEmail('ALEX@EXAMPLE.COM');
    expect(reloadedByEmail, isNotNull);
    expect(reloadedByEmail!.id, user.id);

    await db2.close();
  });

  test(
    'enforces case-insensitive unique username and email constraints',
    () async {
      final db = AppDatabase(
        databasePath: dbPath,
        databaseFactory: databaseFactoryFfi,
      );
      final repo = SqliteUserRepository(db);

      await repo.createUser(buildUser());

      await expectLater(
        () => repo.createUser(
          buildUser(
            id: 'usr_2',
            username: 'ALEX_CITIZEN',
            email: 'other@example.com',
          ),
        ),
        throwsA(isA<DuplicateUserException>()),
      );

      await expectLater(
        () => repo.createUser(
          buildUser(
            id: 'usr_3',
            username: 'other_user',
            email: 'ALEX@EXAMPLE.COM',
          ),
        ),
        throwsA(isA<DuplicateUserException>()),
      );

      await db.close();
    },
  );
}
