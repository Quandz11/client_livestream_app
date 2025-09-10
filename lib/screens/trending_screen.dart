import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/post_card.dart';
import '../models/post.dart';
import 'post_detail_screen.dart';
import 'profile_screen.dart';

class TrendingScreen extends StatefulWidget {
  const TrendingScreen({super.key});

  @override
  State<TrendingScreen> createState() => _TrendingScreenState();
}

class _TrendingScreenState extends State<TrendingScreen>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    // Don't load trending posts since the endpoint doesn't exist
    // The PostService will return empty results
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostProvider>().loadTrendingPosts(refresh: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more posts when near bottom
      final postProvider = context.read<PostProvider>();
      if (postProvider.hasMoreTrendingPosts && !postProvider.isLoadingTrending) {
        postProvider.loadTrendingPosts();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.trending_up,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            const Text('Trending'),
          ],
        ),
      ),
      body: Consumer<PostProvider>(
        builder: (context, postProvider, child) {
          if (postProvider.isLoadingTrending && postProvider.trendingPosts.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (postProvider.error != null && postProvider.trendingPosts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load trending posts',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    postProvider.error!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      postProvider.clearError();
                      postProvider.loadTrendingPosts(refresh: true);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (postProvider.trendingPosts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.trending_neutral,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No trending posts',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Check back later for hot content!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => postProvider.loadTrendingPosts(refresh: true),
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: postProvider.trendingPosts.length + 
                (postProvider.hasMoreTrendingPosts ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == postProvider.trendingPosts.length) {
                  // Loading indicator for pagination
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final post = postProvider.trendingPosts[index];
                return Column(
                  children: [
                    // Trending rank indicator
                    if (index < 3)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              if (index == 0) ...[Colors.amber, Colors.orange],
                              if (index == 1) ...[Colors.grey.shade400, Colors.grey.shade600],
                              if (index == 2) ...[Colors.brown.shade300, Colors.brown.shade500],
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              index == 0 ? Icons.emoji_events : Icons.trending_up,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '#${index + 1} Trending',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_calculateEngagement(post)} engagements',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    PostCard(
                      post: post,
                      onTap: () => _navigateToPostDetail(post.id),
                      onLike: () => _handleLike(post),
                      onComment: () => _navigateToPostDetail(post.id),
                      onShare: () => _handleShare(post),
                      onUserTap: () => _navigateToProfile(post.user.id),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _navigateToPostDetail(int postId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PostDetailScreen(postId: postId),
      ),
    );
  }

  void _navigateToProfile(int userId) {
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser?.id == userId) {
      // Navigate to own profile
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const ProfileScreen(),
        ),
      );
    } else {
      // Navigate to other user's profile
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ProfileScreen(userId: userId),
        ),
      );
    }
  }

  void _handleLike(Post post) {
    final postProvider = context.read<PostProvider>();
    if (post.isLiked) {
      postProvider.unlikePost(post.id);
    } else {
      postProvider.likePost(post.id);
    }
  }

  void _handleShare(Post post) {
    final postProvider = context.read<PostProvider>();
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share internally'),
              onTap: () {
                Navigator.pop(context);
                postProvider.sharePost(post.id, platform: 'INTERNAL');
                _showShareSuccess();
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy link'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement copy link functionality
                _showShareSuccess();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showShareSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post shared successfully!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  int _calculateEngagement(Post post) {
    return post.likeCount + post.commentCount + post.shareCount;
  }
}
