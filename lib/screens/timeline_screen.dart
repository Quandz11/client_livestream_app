import 'package:flutter/material.dart';
import 'dart:developer';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/post_card.dart';
import '../models/post.dart';
import 'create_post_screen.dart';
import 'post_detail_screen.dart';
import 'profile_screen.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen>
    with AutomaticKeepAliveClientMixin {
  final ScrollController _scrollController = ScrollController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    // Test connectivity and load initial posts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _testConnectivityAndLoadPosts();
    });
  }

  Future<void> _testConnectivityAndLoadPosts() async {
    final postProvider = context.read<PostProvider>();
    
    log('Testing backend connectivity...');
    final isConnected = await postProvider.testConnectivity();
    
    if (isConnected) {
      log('Backend connection successful, loading posts...');
      if (mounted) {
        postProvider.loadTimelinePosts(refresh: true);
      }
    } else {
      log('Backend connection failed!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to connect to server. Please check your connection.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
      context.read<PostProvider>().loadMoreTimelinePosts();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timeline'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToCreatePost(),
          ),
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () async {
              log('Debug button pressed');
              await context.read<PostProvider>().debugCheckPostsAndAuth();
            },
          ),
        ],
      ),
      body: Consumer<PostProvider>(
        builder: (context, postProvider, child) {
          if (postProvider.isLoadingTimeline && postProvider.timelinePosts.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (postProvider.error != null && postProvider.timelinePosts.isEmpty) {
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
                    'Failed to load posts',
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
                      postProvider.loadTimelinePosts(refresh: true);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (postProvider.timelinePosts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.post_add,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No posts yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Follow some users or create your first post!',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _navigateToCreatePost(),
                    child: const Text('Create Post'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => postProvider.loadTimelinePosts(refresh: true),
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: postProvider.timelinePosts.length + 
                (postProvider.hasMoreTimelinePosts ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == postProvider.timelinePosts.length) {
                  // Loading indicator for pagination
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final post = postProvider.timelinePosts[index];
                return PostCard(
                  post: post,
                  onTap: () => _navigateToPostDetail(post.id),
                  onLike: () => _handleLike(post),
                  onComment: () => _navigateToPostDetail(post.id),
                  onShare: () => _handleShare(post),
                  onUserTap: () => _navigateToProfile(post.user.id),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _navigateToCreatePost() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CreatePostScreen(),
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
}
