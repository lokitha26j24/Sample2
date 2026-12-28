import '../models/community_post.dart';

class DefaultCommunityPosts {
  DefaultCommunityPosts._();

  static final List<CommunityPost> items = <CommunityPost>[
    CommunityPost(
      id: 'post_aadhaar_tips',
      title: 'Checklist for smooth Aadhaar address update',
      authorName: 'Priya Sharma',
      category: 'Identity Services',
      summary: 'A quick guide on accepted proof-of-address documents.',
      body:
          'When updating your Aadhaar address online, make sure your scanned '
          'document is clear, under 2 MB, and matches the exact spelling of '
          'your name. Utility bills within the last 3 months are processed fastest.',
      postedAt: DateTime.utc(2026, 12, 26),
      likesCount: 24,
      repliesCount: 6,
    ),
    CommunityPost(
      id: 'post_welfare_deadline',
      title: 'Student Grant Application deadline reminder',
      authorName: 'Rohan Verma',
      category: 'Welfare Schemes',
      summary: 'Remember to verify income certificate dates before submitting.',
      body:
          'The municipal student grant window closes at the end of the month. '
          'Ensure your income certificate is valid for the current financial '
          'year and keep your SRV reference number saved for tracking.',
      postedAt: DateTime.utc(2026, 12, 27),
      likesCount: 18,
      repliesCount: 4,
    ),
    CommunityPost(
      id: 'post_voter_id',
      title: 'New Voter ID enrollment camp this weekend',
      authorName: 'Ananya Patel',
      category: 'Public Services',
      summary: 'Local ward offices are hosting walk-in verification desks.',
      body:
          'First-time voters can visit the community center between 10 AM and '
          '4 PM on Saturday with age and address proof for assisted Voter ID '
          'registration and electoral roll checks.',
      postedAt: DateTime.utc(2026, 12, 28),
      likesCount: 31,
      repliesCount: 9,
    ),
  ];
}
