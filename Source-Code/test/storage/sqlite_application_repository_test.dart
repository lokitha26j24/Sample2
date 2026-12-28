import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:servora/data/default_services.dart';
import 'package:servora/repositories/application_repository.dart';
import 'package:servora/services/application_submission_service.dart';
import 'package:servora/storage/app_database.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('servora_app_repo_');
    dbPath = p.join(tempDir.path, 'applications_test.db');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'saves submitted application in SQLite and persists across reopen',
    () async {
      final db1 = AppDatabase(
        databasePath: dbPath,
        databaseFactory: databaseFactoryFfi,
      );
      final repo1 = SqliteApplicationRepository(db1);
      final service = ApplicationSubmissionService(
        InMemoryLocalStorage(),
        repository: repo1,
      );

      final created = await service.submit(
        service: DefaultServices.items.first,
        applicantName: 'Jordan Citizen',
        email: 'jordan@example.com',
        phone: '5559990000',
        address: '45 Republic Avenue',
        notes: 'Priority review',
      );
      expect(created.id, matches(r'^SRV-\d{8}-\d{6}$'));
      await db1.close();

      final db2 = AppDatabase(
        databasePath: dbPath,
        databaseFactory: databaseFactoryFfi,
      );
      final repo2 = SqliteApplicationRepository(db2);
      final found = await repo2.findByReferenceId(created.id);
      expect(found, isNotNull);
      expect(found!.applicantName, 'Jordan Citizen');
      expect(found.serviceTitle, DefaultServices.items.first.title);
      await db2.close();
    },
  );
}
