import 'dart:developer';
import 'package:dio/dio.dart';
import '../core/network/dio_client.dart';
import '../core/constants/api_constants.dart';
import '../models/post.dart';
import '../models/pageable_response.dart';
import '../models/post_detail.dart';
import '../models/create_post_request.dart';
import '../models/update_post_request.dart';

class PostService {
  final DioClient _dioClient;

  PostService(this._dioClient);

  // Test connectivity to backend
  Future<bool> testConnectivity() async {
    try {
      log('Testing connectivity to: ${ApiConstants.baseUrl}');
      final response = await _dioClient.get('${ApiConstants.baseUrl}/posts');
      log('Connectivity test response: ${response.statusCode}');
      log('Available posts: ${response.data}');
      
      // Log the actual posts data to see what's available
      if (response.data != null && response.data['content'] != null) {
        final posts = response.data['content'] as List;
        log('Found ${posts.length} posts');
        for (var post in posts) {
          log('Post ID: ${post['id']}, Caption: ${post['caption']}');
        }
      }
      
      return response.statusCode == 200;
    } catch (e) {
      log('Connectivity test failed: $e');
      return false;
    }
  }

  // Get timeline posts with pagination
  Future<PageableResponse<Post>> getTimelinePosts({
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await _dioClient.get(
        '${ApiConstants.baseUrl}/posts',
        queryParameters: {
          'page': page,
          'size': size,
        },
      );

      log('Timeline posts response: ${response.statusCode} - ${response.data}');
      log('Response data type: ${response.data.runtimeType}');
      log('Base URL used: ${ApiConstants.baseUrl}');

      if (response.data != null) {
        return PageableResponse<Post>.fromJson(
          response.data,
          (json) => Post.fromJson(json),
        );
      } else {
        throw Exception('No data received from server');
      }
    } on DioException catch (e) {
      log('Error getting timeline posts: ${e.message}');
      log('Error response: ${e.response?.data}');
      throw _handleError(e);
    } catch (e) {
      log('Unexpected error getting timeline posts: $e');
      throw Exception('Failed to load timeline posts: $e');
    }
  }

  // Create new post
  Future<Post> createPost(CreatePostRequest request) async {
    try {
      final response = await _dioClient.post(
        '${ApiConstants.baseUrl}/posts',
        data: request.toJson(),
      );

      if (response.data != null) {
        return Post.fromJson(response.data);
      } else {
        throw Exception('No data received from server');
      }
    } on DioException catch (e) {
      log('Error creating post: ${e.message}');
      throw _handleError(e);
    } catch (e) {
      log('Unexpected error creating post: $e');
      throw Exception('Failed to create post: $e');
    }
  }

  // Get post by ID (with comments) - NOW IMPLEMENTED
  Future<PostDetail> getPostById(int postId) async {
    try {
      log('Getting post detail for ID: $postId');
      
      final response = await _dioClient.get('${ApiConstants.baseUrl}/posts/$postId');

      log('Post detail response status: ${response.statusCode}');
      log('Post detail response data: ${response.data}');

      if (response.data != null) {
        return PostDetail.fromJson(response.data);
      } else {
        throw Exception('No data received from server');
      }
    } on DioException catch (e) {
      log('DioException getting post by ID: Type=${e.type}, Message=${e.message}');
      log('Response status: ${e.response?.statusCode}');
      log('Response data: ${e.response?.data}');
      throw _handleError(e);
    } catch (e) {
      log('Unexpected error getting post by ID: $e');
      throw Exception('Failed to load post details: $e');
    }
  }

  // Update post - NOT IMPLEMENTED in backend
  Future<Post> updatePost(int postId, UpdatePostRequest request) async {
    try {
      log('WARNING: Update post endpoint not implemented in backend');
      throw Exception('Update post functionality not implemented in backend');
    } catch (e) {
      log('Error updating post: $e');
      throw Exception('Failed to update post: $e');
    }
  }

  // Delete post - NOT IMPLEMENTED in backend
  Future<void> deletePost(int postId) async {
    try {
      log('WARNING: Delete post endpoint not implemented in backend');
      throw Exception('Delete post functionality not implemented in backend');
    } catch (e) {
      log('Error deleting post: $e');
      throw Exception('Failed to delete post: $e');
    }
  }

  // Like post - NOW IMPLEMENTED
  Future<Post> likePost(int postId) async {
    try {
      log('Liking post ID: $postId');
      
      final response = await _dioClient.post('${ApiConstants.baseUrl}/posts/$postId/like');

      if (response.data != null) {
        return Post.fromJson(response.data);
      } else {
        throw Exception('No data received from server');
      }
    } on DioException catch (e) {
      log('Error liking post: ${e.message}');
      throw _handleError(e);
    } catch (e) {
      log('Unexpected error liking post: $e');
      throw Exception('Failed to like post: $e');
    }
  }

  // Unlike post - NOW IMPLEMENTED  
  Future<Post> unlikePost(int postId) async {
    try {
      log('Unliking post ID: $postId');
      
      final response = await _dioClient.delete('${ApiConstants.baseUrl}/posts/$postId/like');

      if (response.data != null) {
        return Post.fromJson(response.data);
      } else {
        throw Exception('No data received from server');
      }
    } on DioException catch (e) {
      log('Error unliking post: ${e.message}');
      throw _handleError(e);
    } catch (e) {
      log('Unexpected error unliking post: $e');
      throw Exception('Failed to unlike post: $e');
    }
  }

  // Share post - NOW IMPLEMENTED
  Future<Post> sharePost(int postId, {String platform = 'INTERNAL'}) async {
    try {
      log('Sharing post ID: $postId with platform: $platform');
      
      final response = await _dioClient.post(
        '${ApiConstants.baseUrl}/posts/$postId/share',
        queryParameters: {'platform': platform},
      );

      if (response.data != null) {
        return Post.fromJson(response.data);
      } else {
        throw Exception('No data received from server');
      }
    } catch (e) {
      log('Error sharing post: $e');
      throw Exception('Failed to share post: $e');
    }
  }

  // Get trending posts - NOW IMPLEMENTED
  Future<PageableResponse<Post>> getTrendingPosts({
    int page = 0,
    int size = 10,
  }) async {
    try {
      log('Getting trending posts page: $page, size: $size');
      
      final response = await _dioClient.get(
        '${ApiConstants.baseUrl}/posts/trending',
        queryParameters: {
          'page': page,
          'size': size,
        },
      );

      if (response.data != null) {
        return PageableResponse<Post>.fromJson(
          response.data,
          (json) => Post.fromJson(json),
        );
      } else {
        throw Exception('No data received from server');
      }
    } on DioException catch (e) {
      log('Error getting trending posts: ${e.message}');
      throw _handleError(e);
    } catch (e) {
      log('Unexpected error getting trending posts: $e');
      throw Exception('Failed to load trending posts: $e');
    }
  }

  // Get user posts - NOW IMPLEMENTED
  Future<PageableResponse<Post>> getUserPosts(
    int userId, {
    int page = 0,
    int size = 10,
  }) async {
    try {
      log('Getting user posts for userId: $userId, page: $page, size: $size');
      
      final response = await _dioClient.get(
        '${ApiConstants.baseUrl}/posts/users/$userId',
        queryParameters: {
          'page': page,
          'size': size,
        },
      );

      if (response.data != null) {
        return PageableResponse<Post>.fromJson(
          response.data,
          (json) => Post.fromJson(json),
        );
      } else {
        throw Exception('No data received from server');
      }
    } on DioException catch (e) {
      log('Error getting user posts: ${e.message}');
      throw _handleError(e);
    } catch (e) {
      log('Unexpected error getting user posts: $e');
      throw Exception('Failed to load user posts: $e');
    }
  }

  // Handle Dio errors
  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timeout. Please check your internet connection.');
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final errorMessage = error.response?.data?['message'] ?? 'Server error occurred';
        
        switch (statusCode) {
          case 400:
            return Exception('Bad request: $errorMessage');
          case 401:
            return Exception('Authentication failed. Please login again.');
          case 403:
            return Exception('Access denied: $errorMessage');
          case 404:
            return Exception('Post not found');
          case 422:
            return Exception('Validation error: $errorMessage');
          case 500:
            return Exception('Server error. Please try again later.');
          default:
            return Exception('Error $statusCode: $errorMessage');
        }
      
      case DioExceptionType.cancel:
        return Exception('Request was cancelled');
      
      case DioExceptionType.connectionError:
        return Exception('No internet connection');
      
      case DioExceptionType.badCertificate:
        return Exception('Security certificate error');
      
      case DioExceptionType.unknown:
        return Exception('An unexpected error occurred: ${error.message}');
    }
  }
}
