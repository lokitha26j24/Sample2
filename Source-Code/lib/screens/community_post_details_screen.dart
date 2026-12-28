import 'package:flutter/material.dart';

import '../models/community_post.dart';
import '../theme/app_colors.dart';
import '../widgets/responsive_container.dart';

class CommunityPostDetailsScreen extends StatelessWidget {
  const CommunityPostDetailsScreen({super.key, required this.post});

  final CommunityPost post;

  String _formatDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Community Post')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveContainer(
            maxWidth: 720,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        post.category,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(post.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          post.authorName,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _formatDate(post.postedAt),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    Text(post.body, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(
                          Icons.thumb_up_outlined,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.likesCount} helpful',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(width: 20),
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                          color: AppColors.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${post.repliesCount} replies',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
