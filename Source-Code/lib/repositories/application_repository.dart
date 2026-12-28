import 'package:sqflite/sqflite.dart';

import '../models/service_application.dart';
import '../storage/app_database.dart';

abstract class ApplicationRepository {
  Future<void> saveApplication(ServiceApplication application);
  Future<List<ServiceApplication>> fetchApplications();
  Future<ServiceApplication?> findByReferenceId(String referenceId);
}

class SqliteApplicationRepository implements ApplicationRepository {
  SqliteApplicationRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<void> saveApplication(ServiceApplication application) async {
    final db = await _appDatabase.database;
    await db.insert(
      AppDatabase.applicationsTable,
      application.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  @override
  Future<List<ServiceApplication>> fetchApplications() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.applicationsTable,
      orderBy: 'submitted_at DESC',
    );
    return rows.map(ServiceApplication.fromDbMap).toList();
  }

  @override
  Future<ServiceApplication?> findByReferenceId(String referenceId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.applicationsTable,
      where: 'id = ?',
      whereArgs: <Object?>[referenceId.trim()],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return ServiceApplication.fromDbMap(rows.first);
  }
}

class InMemoryApplicationRepository implements ApplicationRepository {
  final List<ServiceApplication> _items = <ServiceApplication>[];

  @override
  Future<void> saveApplication(ServiceApplication application) async {
    _items.insert(0, application);
  }

  @override
  Future<List<ServiceApplication>> fetchApplications() async {
    return List<ServiceApplication>.unmodifiable(_items);
  }

  @override
  Future<ServiceApplication?> findByReferenceId(String referenceId) async {
    final target = referenceId.trim();
    for (final item in _items) {
      if (item.id == target) {
        return item;
      }
    }
    return null;
  }
}
