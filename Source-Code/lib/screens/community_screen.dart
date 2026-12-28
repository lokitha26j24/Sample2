import 'package:flutter/material.dart';

import '../data/default_community_posts.dart';
import '../models/community_post.dart';
import '../repositories/community_repository.dart';
import '../widgets/community_post_card.dart';
import '../widgets/responsive_container.dart';
import 'community_post_details_screen.dart';
import 'create_post_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, this.posts, this.repository});

  final List<CommunityPost>? posts;
  final CommunityRepository? repository;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late final CommunityRepository _repository;
  List<CommunityPost> _posts = <CommunityPost>[];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? InMemoryCommunityRepository();
    if (widget.posts != null) {
      _posts = widget.posts!;
    } else {
      _posts = List<CommunityPost>.from(DefaultCommunityPosts.items);
      _loadSavedPosts();
    }
  }

  Future<void> _loadSavedPosts() async {
    final saved = await _repository.fetchPosts();
    if (!mounted || saved.isEmpty) {
      return;
    }
    setState(() {
      _posts = <CommunityPost>[...saved, ...DefaultCommunityPosts.items];
    });
  }

  Future<void> _openCreatePost() async {
    final created = await Navigator.of(context).push<CommunityPost>(
      MaterialPageRoute<CommunityPost>(
        builder: (_) => CreatePostScreen(repository: _repository),
      ),
    );
    if (created != null && mounted) {
      setState(() {
        _posts = <CommunityPost>[created, ..._posts];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePost,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create Post'),
      ),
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
                  itemCount: _posts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final post = _posts[index];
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
