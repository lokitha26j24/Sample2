import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:servora/storage/app_database.dart';
import 'package:servora/storage/session_storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('servora_session_test_');
    dbPath = p.join(tempDir.path, 'session_test.db');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'SqliteSessionStorage persists session across reopen and clears cleanly',
    () async {
      final db1 = AppDatabase(
        databasePath: dbPath,
        databaseFactory: databaseFactoryFfi,
      );
      final storage1 = SqliteSessionStorage(db1);

      expect(await storage1.readSession(), isNull);

      await storage1.saveSession(userId: 'usr_42', token: 'tok_abcdef123456');
      await db1.close();

      final db2 = AppDatabase(
        databasePath: dbPath,
        databaseFactory: databaseFactoryFfi,
      );
      final storage2 = SqliteSessionStorage(db2);

      final restored = await storage2.readSession();
      expect(restored, isNotNull);
      expect(restored!.userId, 'usr_42');
      expect(restored.token, 'tok_abcdef123456');

      await storage2.clearSession();
      expect(await storage2.readSession(), isNull);

      await db2.close();
    },
  );
}
