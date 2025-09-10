import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../core/storage/storage_service.dart';
import '../core/constants/storage_keys.dart';
import '../models/api_response.dart';
import '../models/user.dart';
import '../models/user_requests.dart';

class UserService {
  late ApiClient _apiClient;
  late StorageService _storageService;

  UserService._internal();  
  static UserService? _instance;

  static Future<UserService> getInstance() async {
    if (_instance == null) {
      _instance = UserService._internal();
      await _instance!._initialize();
    }
    return _instance!;
  }

  Future<void> _initialize() async {
    _apiClient = await ApiClient.getInstance();
    _storageService = await StorageService.getInstance();
  }

  Future<ApiResponse<User>> getUserProfile() async {
    try {
      final response = await _apiClient.dio.get(
        ApiConstants.baseUrl + ApiConstants.userProfile,
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data['data']);
        
        // Update stored user data
        await _storageService.setObject(StorageKeys.userData, user.toJson());
        
        return ApiResponse.success(
          response.data['message'] ?? 'Profile retrieved successfully',
          user,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to get profile',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to get profile: ${e.toString()}');
    }
  }

  Future<ApiResponse<User>> updateProfile(UpdateProfileRequest request) async {
    try {
      final response = await _apiClient.dio.put(
        ApiConstants.baseUrl + ApiConstants.updateProfile,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data['data']);
        
        // Update stored user data
        await _storageService.setObject(StorageKeys.userData, user.toJson());
        
        return ApiResponse.success(
          response.data['message'] ?? 'Profile updated successfully',
          user,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to update profile',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to update profile: ${e.toString()}');
    }
  }

  Future<ApiResponse<User>> getUserById(int userId) async {
    try {
      final response = await _apiClient.dio.get(
        ApiConstants.baseUrl + ApiConstants.getUserById + '/$userId',
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data['data']);
        return ApiResponse.success(
          response.data['message'] ?? 'User retrieved successfully',
          user,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to get user',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to get user: ${e.toString()}');
    }
  }

  Future<ApiResponse<String>> followUser(int userId) async {
    try {
      final endpoint = ApiConstants.followUser.replaceAll('{id}', userId.toString());
      final response = await _apiClient.dio.post(
        ApiConstants.baseUrl + endpoint,
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(
          response.data['message'] ?? 'User followed successfully',
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to follow user',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to follow user: ${e.toString()}');
    }
  }

  Future<ApiResponse<String>> unfollowUser(int userId) async {
    try {
      final endpoint = ApiConstants.unfollowUser.replaceAll('{id}', userId.toString());
      final response = await _apiClient.dio.delete(
        ApiConstants.baseUrl + endpoint,
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(
          response.data['message'] ?? 'User unfollowed successfully',
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to unfollow user',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to unfollow user: ${e.toString()}');
    }
  }

  Future<ApiResponse<List<User>>> getFollowers(int userId, {int page = 0, int size = 10}) async {
    try {
      final endpoint = ApiConstants.getFollowers.replaceAll('{id}', userId.toString());
      final response = await _apiClient.dio.get(
        ApiConstants.baseUrl + endpoint,
        queryParameters: {'page': page, 'size': size},
      );

      if (response.statusCode == 200) {
        final List<dynamic> followersJson = response.data['data']['content'];
        final followers = followersJson.map((json) => User.fromJson(json)).toList();
        
        return ApiResponse.success(
          response.data['message'] ?? 'Followers retrieved successfully',
          followers,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to get followers',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to get followers: ${e.toString()}');
    }
  }

  Future<ApiResponse<List<User>>> getFollowing(int userId, {int page = 0, int size = 10}) async {
    try {
      final endpoint = ApiConstants.getFollowing.replaceAll('{id}', userId.toString());
      final response = await _apiClient.dio.get(
        ApiConstants.baseUrl + endpoint,
        queryParameters: {'page': page, 'size': size},
      );

      if (response.statusCode == 200) {
        final List<dynamic> followingJson = response.data['data']['content'];
        final following = followingJson.map((json) => User.fromJson(json)).toList();
        
        return ApiResponse.success(
          response.data['message'] ?? 'Following retrieved successfully',
          following,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to get following',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to get following: ${e.toString()}');
    }
  }

  Future<ApiResponse<List<User>>> searchUsers(String query, {int page = 0, int size = 10}) async {
    try {
      final response = await _apiClient.dio.get(
        ApiConstants.baseUrl + ApiConstants.searchUsers,
        queryParameters: {'query': query, 'page': page, 'size': size},
      );

      if (response.statusCode == 200) {
        final List<dynamic> usersJson = response.data['data']['content'];
        final users = usersJson.map((json) => User.fromJson(json)).toList();
        
        return ApiResponse.success(
          response.data['message'] ?? 'Users retrieved successfully',
          users,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to search users',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Failed to search users: ${e.toString()}');
    }
  }
}
