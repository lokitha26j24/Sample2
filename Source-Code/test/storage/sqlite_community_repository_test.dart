import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:servora/models/community_post.dart';
import 'package:servora/repositories/community_repository.dart';
import 'package:servora/storage/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('servora_posts_repo_');
    dbPath = p.join(tempDir.path, 'posts_test.db');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('persists community posts in SQLite across reopen', () async {
    final db1 = AppDatabase(
      databasePath: dbPath,
      databaseFactory: databaseFactoryFfi,
    );
    final repo1 = SqliteCommunityRepository(db1);

    final post = CommunityPost(
      id: 'post_101',
      title: 'Ward office timing update',
      authorName: 'Alex Citizen',
      authorId: 'usr_1',
      category: 'Public Services',
      summary: 'Extended hours on Friday.',
      body: 'The ward office will stay open until 6 PM this Friday.',
      postedAt: DateTime.utc(2026, 12, 28, 12, 0),
    );
    await repo1.createPost(post);
    await db1.close();

    final db2 = AppDatabase(
      databasePath: dbPath,
      databaseFactory: databaseFactoryFfi,
    );
    final repo2 = SqliteCommunityRepository(db2);
    final loaded = await repo2.fetchPosts();
    expect(loaded.length, 1);
    expect(loaded.first.id, 'post_101');
    expect(loaded.first.authorId, 'usr_1');
    expect(loaded.first.authorName, 'Alex Citizen');
    await db2.close();
  });
}
