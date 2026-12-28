class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.title,
    required this.authorName,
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
  final String category;
  final String summary;
  final String body;
  final DateTime postedAt;
  final int likesCount;
  final int repliesCount;
}
