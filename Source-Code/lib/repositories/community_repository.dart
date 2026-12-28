import 'package:sqflite/sqflite.dart';

import '../models/community_post.dart';
import '../storage/app_database.dart';

abstract class CommunityRepository {
  Future<void> createPost(CommunityPost post);
  Future<List<CommunityPost>> fetchPosts();
}

class SqliteCommunityRepository implements CommunityRepository {
  SqliteCommunityRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<void> createPost(CommunityPost post) async {
    final db = await _appDatabase.database;
    await db.insert(
      AppDatabase.communityPostsTable,
      post.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  @override
  Future<List<CommunityPost>> fetchPosts() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.communityPostsTable,
      orderBy: 'posted_at DESC',
    );
    return rows.map(CommunityPost.fromDbMap).toList();
  }
}

class InMemoryCommunityRepository implements CommunityRepository {
  final List<CommunityPost> _posts = <CommunityPost>[];

  @override
  Future<void> createPost(CommunityPost post) async {
    _posts.insert(0, post);
  }

  @override
  Future<List<CommunityPost>> fetchPosts() async {
    return List<CommunityPost>.unmodifiable(_posts);
  }
}
