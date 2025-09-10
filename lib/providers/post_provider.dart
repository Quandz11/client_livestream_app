import 'dart:developer';
import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../models/post_detail.dart';
import '../models/create_post_request.dart';
import '../models/update_post_request.dart';
import '../services/post_service.dart';
import '../services/auth_service.dart';

class PostProvider extends ChangeNotifier {
  final PostService _postService;

  PostProvider(this._postService);

  // State variables
  List<Post> _timelinePosts = [];
  List<Post> _trendingPosts = [];
  List<Post> _userPosts = [];
  
  final Map<int, PostDetail> _postDetails = {};
  
  bool _isLoadingTimeline = false;
  bool _isLoadingTrending = false;
  bool _isLoadingUserPosts = false;
  bool _isLoadingPostDetail = false;
  bool _isCreatingPost = false;
  
  bool _hasMoreTimelinePosts = true;
  bool _hasMoreTrendingPosts = true;
  bool _hasMoreUserPosts = true;
  
  int _currentTimelinePage = 0;
  int _currentTrendingPage = 0;
  int _currentUserPostsPage = 0;
  
  String? _error;

  // Getters
  List<Post> get timelinePosts => _timelinePosts;
  List<Post> get trendingPosts => _trendingPosts;
  List<Post> get userPosts => _userPosts;
  
  Map<int, PostDetail> get postDetails => _postDetails;
  
  bool get isLoadingTimeline => _isLoadingTimeline;
  bool get isLoadingTrending => _isLoadingTrending;
  bool get isLoadingUserPosts => _isLoadingUserPosts;
  bool get isLoadingPostDetail => _isLoadingPostDetail;
  bool get isCreatingPost => _isCreatingPost;
  
  bool get hasMoreTimelinePosts => _hasMoreTimelinePosts;
  bool get hasMoreTrendingPosts => _hasMoreTrendingPosts;
  bool get hasMoreUserPosts => _hasMoreUserPosts;
  
  String? get error => _error;

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Test backend connectivity
  Future<bool> testConnectivity() async {
    try {
      log('Testing connectivity from PostProvider...');
      return await _postService.testConnectivity();
    } catch (e) {
      log('Connectivity test failed in PostProvider: $e');
      return false;
    }
  }

  // Debug method to check authentication and available posts
  Future<void> debugCheckPostsAndAuth() async {
    try {
      log('=== DEBUG: Checking posts and authentication ===');
      
      // First check auth status
      final authService = await AuthService.getInstance();
      await authService.debugAuthStatus();
      
      // Try to load timeline posts to see if we're authenticated
      final response = await _postService.getTimelinePosts();
      log('Timeline posts loaded successfully');
      log('Found ${response.content.length} posts in timeline');
      
      // Log the IDs of available posts
      for (var post in response.content) {
        log('Available post ID: ${post.id}, Caption: ${post.caption}');
      }
      
    } catch (e) {
      log('DEBUG: Failed to load posts - $e');
      if (e.toString().contains('Unauthorized') || e.toString().contains('Token')) {
        log('DEBUG: Authentication issue detected');
      }
    }
  }

  // Load timeline posts (initial load)
  Future<void> loadTimelinePosts({bool refresh = false}) async {
    if (_isLoadingTimeline) return;

    try {
      _isLoadingTimeline = true;
      _error = null;
      
      if (refresh) {
        _currentTimelinePage = 0;
        _hasMoreTimelinePosts = true;
      }
      
      notifyListeners();

      final response = await _postService.getTimelinePosts(
        page: _currentTimelinePage,
        size: 10,
      );

      if (refresh) {
        _timelinePosts = response.content;
      } else {
        _timelinePosts.addAll(response.content);
      }

      _hasMoreTimelinePosts = !response.last;
      _currentTimelinePage++;

    } catch (e) {
      _error = e.toString();
      log('Error loading timeline posts: $e');
    } finally {
      _isLoadingTimeline = false;
      notifyListeners();
    }
  }

  // Load more timeline posts (pagination)
  Future<void> loadMoreTimelinePosts() async {
    if (!_hasMoreTimelinePosts || _isLoadingTimeline) return;
    await loadTimelinePosts();
  }

  // Load trending posts
  Future<void> loadTrendingPosts({bool refresh = false}) async {
    if (_isLoadingTrending) return;

    try {
      _isLoadingTrending = true;
      _error = null;
      
      if (refresh) {
        _currentTrendingPage = 0;
        _hasMoreTrendingPosts = true;
      }
      
      notifyListeners();

      final response = await _postService.getTrendingPosts(
        page: _currentTrendingPage,
        size: 10,
      );

      if (refresh) {
        _trendingPosts = response.content;
      } else {
        _trendingPosts.addAll(response.content);
      }

      _hasMoreTrendingPosts = !response.last;
      _currentTrendingPage++;

    } catch (e) {
      _error = e.toString();
      log('Error loading trending posts: $e');
    } finally {
      _isLoadingTrending = false;
      notifyListeners();
    }
  }

  // Load user posts
  Future<void> loadUserPosts(int userId, {bool refresh = false}) async {
    if (_isLoadingUserPosts) return;

    try {
      _isLoadingUserPosts = true;
      _error = null;
      
      if (refresh) {
        _currentUserPostsPage = 0;
        _hasMoreUserPosts = true;
      }
      
      notifyListeners();

      final response = await _postService.getUserPosts(
        userId,
        page: _currentUserPostsPage,
        size: 10,
      );

      if (refresh) {
        _userPosts = response.content;
      } else {
        _userPosts.addAll(response.content);
      }

      _hasMoreUserPosts = !response.last;
      _currentUserPostsPage++;

    } catch (e) {
      _error = e.toString();
      log('Error loading user posts: $e');
    } finally {
      _isLoadingUserPosts = false;
      notifyListeners();
    }
  }

  // Get post detail by ID (now implemented in backend)
  Future<PostDetail?> getPostDetail(int postId) async {
    if (_isLoadingPostDetail) return _postDetails[postId];

    // Check if we already have this post detail
    if (_postDetails.containsKey(postId)) {
      return _postDetails[postId];
    }

    try {
      _isLoadingPostDetail = true;
      _error = null;
      
      final postDetail = await _postService.getPostById(postId);
      _postDetails[postId] = postDetail;
      
      return postDetail;

    } catch (e) {
      _error = e.toString();
      log('Error loading post detail: $e');
      return null;
    } finally {
      _isLoadingPostDetail = false;
      notifyListeners();
    }
  }

  // Create new post
  Future<bool> createPost(CreatePostRequest request) async {
    if (_isCreatingPost) return false;

    try {
      _isCreatingPost = true;
      _error = null;
      notifyListeners();

      final newPost = await _postService.createPost(request);
      
      // Add to beginning of timeline
      _timelinePosts.insert(0, newPost);
      
      return true;

    } catch (e) {
      _error = e.toString();
      log('Error creating post: $e');
      return false;
    } finally {
      _isCreatingPost = false;
      notifyListeners();
    }
  }

  // Update post
  Future<bool> updatePost(int postId, UpdatePostRequest request) async {
    try {
      _error = null;
      
      final updatedPost = await _postService.updatePost(postId, request);
      
      // Update in timeline
      final timelineIndex = _timelinePosts.indexWhere((p) => p.id == postId);
      if (timelineIndex != -1) {
        _timelinePosts[timelineIndex] = updatedPost;
      }
      
      // Update in trending
      final trendingIndex = _trendingPosts.indexWhere((p) => p.id == postId);
      if (trendingIndex != -1) {
        _trendingPosts[trendingIndex] = updatedPost;
      }
      
      // Update in user posts
      final userPostIndex = _userPosts.indexWhere((p) => p.id == postId);
      if (userPostIndex != -1) {
        _userPosts[userPostIndex] = updatedPost;
      }
      
      notifyListeners();
      return true;

    } catch (e) {
      _error = e.toString();
      log('Error updating post: $e');
      return false;
    }
  }

  // Delete post
  Future<bool> deletePost(int postId) async {
    try {
      _error = null;
      
      await _postService.deletePost(postId);
      
      // Remove from all lists
      _timelinePosts.removeWhere((p) => p.id == postId);
      _trendingPosts.removeWhere((p) => p.id == postId);
      _userPosts.removeWhere((p) => p.id == postId);
      _postDetails.remove(postId);
      
      notifyListeners();
      return true;

    } catch (e) {
      _error = e.toString();
      log('Error deleting post: $e');
      return false;
    }
  }

  // Like post (now implemented in backend)
  Future<void> likePost(int postId) async {
    try {
      _error = null;
      
      // Optimistic update
      _updatePostLikeStatus(postId, true);
      notifyListeners();
      
      final updatedPost = await _postService.likePost(postId);
      _updatePostInAllLists(updatedPost);
      
    } catch (e) {
      // Revert optimistic update
      _updatePostLikeStatus(postId, false);
      _error = e.toString();
      log('Error liking post: $e');
      notifyListeners();
    }
  }

  // Unlike post (now implemented in backend)
  Future<void> unlikePost(int postId) async {
    try {
      _error = null;
      
      // Optimistic update
      _updatePostLikeStatus(postId, false);
      notifyListeners();
      
      final updatedPost = await _postService.unlikePost(postId);
      _updatePostInAllLists(updatedPost);
      
    } catch (e) {
      // Revert optimistic update
      _updatePostLikeStatus(postId, true);
      _error = e.toString();
      log('Error unliking post: $e');
      notifyListeners();
    }
  }

  // Share post (now implemented in backend)
  Future<void> sharePost(int postId, {String platform = 'INTERNAL'}) async {
    try {
      _error = null;
      
      final updatedPost = await _postService.sharePost(postId, platform: platform);
      _updatePostInAllLists(updatedPost);
      
    } catch (e) {
      _error = e.toString();
      log('Error sharing post: $e');
    }
    notifyListeners();
  }

  // Helper method to update post like status optimistically
  void _updatePostLikeStatus(int postId, bool isLiked) {
    // Update in timeline
    final timelineIndex = _timelinePosts.indexWhere((p) => p.id == postId);
    if (timelineIndex != -1) {
      final post = _timelinePosts[timelineIndex];
      _timelinePosts[timelineIndex] = post.copyWith(
        isLiked: isLiked,
        likeCount: isLiked ? post.likeCount + 1 : post.likeCount - 1,
      );
    }
    
    // Update in trending
    final trendingIndex = _trendingPosts.indexWhere((p) => p.id == postId);
    if (trendingIndex != -1) {
      final post = _trendingPosts[trendingIndex];
      _trendingPosts[trendingIndex] = post.copyWith(
        isLiked: isLiked,
        likeCount: isLiked ? post.likeCount + 1 : post.likeCount - 1,
      );
    }
    
    // Update in user posts
    final userPostIndex = _userPosts.indexWhere((p) => p.id == postId);
    if (userPostIndex != -1) {
      final post = _userPosts[userPostIndex];
      _userPosts[userPostIndex] = post.copyWith(
        isLiked: isLiked,
        likeCount: isLiked ? post.likeCount + 1 : post.likeCount - 1,
      );
    }
    
    notifyListeners();
  }

  // Helper method to update post in all lists after server response
  void _updatePostInAllLists(Post updatedPost) {
    // Update in timeline
    final timelineIndex = _timelinePosts.indexWhere((p) => p.id == updatedPost.id);
    if (timelineIndex != -1) {
      _timelinePosts[timelineIndex] = updatedPost;
    }
    
    // Update in trending
    final trendingIndex = _trendingPosts.indexWhere((p) => p.id == updatedPost.id);
    if (trendingIndex != -1) {
      _trendingPosts[trendingIndex] = updatedPost;
    }
    
    // Update in user posts
    final userPostIndex = _userPosts.indexWhere((p) => p.id == updatedPost.id);
    if (userPostIndex != -1) {
      _userPosts[userPostIndex] = updatedPost;
    }
    
    notifyListeners();
  }

  // Refresh all posts
  Future<void> refreshAll() async {
    await Future.wait([
      loadTimelinePosts(refresh: true),
      loadTrendingPosts(refresh: true),
    ]);
  }

  // Clear all data
  void clear() {
    _timelinePosts.clear();
    _trendingPosts.clear();
    _userPosts.clear();
    _postDetails.clear();
    
    _currentTimelinePage = 0;
    _currentTrendingPage = 0;
    _currentUserPostsPage = 0;
    
    _hasMoreTimelinePosts = true;
    _hasMoreTrendingPosts = true;
    _hasMoreUserPosts = true;
    
    _error = null;
    
    notifyListeners();
  }
}
