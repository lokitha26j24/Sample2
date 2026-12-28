class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.title,
    required this.authorName,
    this.authorId = 'community',
    required this.category,
    required this.summary,
    required this.body,
    required this.postedAt,
    this.likesCount = 0,
    this.repliesCount = 0,
  });

  final String id;
  final String title;
  final String authorName;
  final String authorId;
  final String category;
  final String summary;
  final String body;
  final DateTime postedAt;
  final int likesCount;
  final int repliesCount;

  Map<String, Object?> toDbMap() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'author_name': authorName,
      'author_id': authorId,
      'category': category,
      'summary': summary,
      'body': body,
      'posted_at': postedAt.toIso8601String(),
      'likes_count': likesCount,
      'replies_count': repliesCount,
    };
  }

  factory CommunityPost.fromDbMap(Map<String, Object?> map) {
    return CommunityPost(
      id: map['id'] as String,
      title: map['title'] as String,
      authorName: map['author_name'] as String,
      authorId: map['author_id'] as String? ?? 'community',
      category: map['category'] as String,
      summary: map['summary'] as String,
      body: map['body'] as String,
      postedAt: DateTime.parse(map['posted_at'] as String),
      likesCount: map['likes_count'] as int? ?? 0,
      repliesCount: map['replies_count'] as int? ?? 0,
    );
  }
}
