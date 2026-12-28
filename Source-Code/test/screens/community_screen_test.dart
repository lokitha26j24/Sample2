import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/data/default_community_posts.dart';
import 'package:servora/screens/community_post_details_screen.dart';
import 'package:servora/screens/community_screen.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets('CommunityScreen displays posts and navigates to post details', (
    WidgetTester tester,
  ) async {
    final firstPost = DefaultCommunityPosts.items.first;

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const CommunityScreen()),
    );

    expect(find.text('Public-Service Discussions'), findsOneWidget);
    expect(find.text(firstPost.title), findsOneWidget);
    expect(find.text(firstPost.authorName), findsOneWidget);

    await tester.tap(find.text(firstPost.title));
    await tester.pumpAndSettle();

    expect(find.byType(CommunityPostDetailsScreen), findsOneWidget);
    expect(find.text(firstPost.body), findsOneWidget);
    expect(find.text('${firstPost.likesCount} helpful'), findsOneWidget);
  });
}
