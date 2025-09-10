import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/user_requests.dart';
import '../services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService;
  
  User? _currentUser;
  List<User> _searchResults = [];
  List<User> _followers = [];
  List<User> _following = [];
  bool _isLoading = false;
  String? _errorMessage;

  UserProvider(this._userService);

  // Getters
  User? get currentUser => _currentUser;
  List<User> get searchResults => _searchResults;
  List<User> get followers => _followers;
  List<User> get following => _following;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  Future<bool> loadUserProfile() async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.getUserProfile();

      if (response.success && response.data != null) {
        _currentUser = response.data;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to load profile: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? bio,
    String? avatarUrl,
    Map<String, String>? socialLinks,
    bool? isPrivate,
    bool? allowDirectMessages,
    bool? showOnlineStatus,
    bool? emailNotifications,
    bool? pushNotifications,
    bool? liveNotifications,
    bool? followNotifications,
    bool? messageNotifications,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final request = UpdateProfileRequest(
        fullName: fullName,
        bio: bio,
        avatarUrl: avatarUrl,
        socialLinks: socialLinks,
        isPrivate: isPrivate,
        allowDirectMessages: allowDirectMessages,
        showOnlineStatus: showOnlineStatus,
        emailNotifications: emailNotifications,
        pushNotifications: pushNotifications,
        liveNotifications: liveNotifications,
        followNotifications: followNotifications,
        messageNotifications: messageNotifications,
      );

      final response = await _userService.updateProfile(request);

      if (response.success && response.data != null) {
        _currentUser = response.data;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to update profile: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<User?> getUserById(int userId) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.getUserById(userId);

      if (response.success && response.data != null) {
        _setLoading(false);
        return response.data;
      } else {
        _setError(response.message);
        _setLoading(false);
        return null;
      }
    } catch (e) {
      _setError('Failed to get user: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }

  Future<bool> followUser(int userId) async { 
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.followUser(userId);

      if (response.success) {
        // Update current user's following count if it's the current user
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(
            followingCount: _currentUser!.followingCount + 1,
          );
        }
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to follow user: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> unfollowUser(int userId) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.unfollowUser(userId);

      if (response.success) {
        // Update current user's following count if it's the current user
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(
            followingCount: _currentUser!.followingCount - 1,
          );
        }
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to unfollow user: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loadFollowers(int userId, {int page = 0, int size = 10}) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.getFollowers(userId, page: page, size: size);

      if (response.success && response.data != null) {
        _followers = response.data!;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to load followers: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loadFollowing(int userId, {int page = 0, int size = 10}) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.getFollowing(userId, page: page, size: size);

      if (response.success && response.data != null) {
        _following = response.data!;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to load following: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> searchUsers(String query, {int page = 0, int size = 10}) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _userService.searchUsers(query, page: page, size: size);

      if (response.success && response.data != null) {
        _searchResults = response.data!;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Failed to search users: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  void updateCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }

  void clearSearchResults() {
    _searchResults.clear();
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
