import 'package:flutter/material.dart';

import '../data/default_community_posts.dart';
import '../models/community_post.dart';
import '../widgets/community_post_card.dart';
import '../widgets/responsive_container.dart';
import 'community_post_details_screen.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key, this.posts});

  final List<CommunityPost>? posts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = posts ?? DefaultCommunityPosts.items;

    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Public-Service Discussions',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Helpful updates and tips shared by citizens.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final post = items[index];
                    return CommunityPostCard(
                      post: post,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              CommunityPostDetailsScreen(post: post),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
