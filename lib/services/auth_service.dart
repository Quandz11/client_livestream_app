import '../core/network/api_client.dart';
import '../core/constants/api_constants.dart';
import '../core/storage/storage_service.dart';
import '../core/constants/storage_keys.dart';
import '../models/api_response.dart';
import '../models/auth_response.dart';
import '../models/auth_requests.dart';
import '../models/user.dart';
import 'dart:developer';

class AuthService {
  late ApiClient _apiClient;
  late StorageService _storageService;

  AuthService._internal();
  static AuthService? _instance;

  static Future<AuthService> getInstance() async {
    if (_instance == null) {
      _instance = AuthService._internal();
      await _instance!._initialize();
    }
    return _instance!;
  }

  Future<void> _initialize() async {
    _apiClient = await ApiClient.getInstance();
    _storageService = await StorageService.getInstance();
  }

  Future<ApiResponse<AuthResponse>> login(LoginRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.baseUrl + ApiConstants.login,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(response.data['data']);
        
        // Save tokens and user data
        await _saveAuthData(authResponse, request.rememberMe);
        
        return ApiResponse.success(
          response.data['message'] ?? 'Login successful',
          authResponse,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Login failed',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Login failed: ${e.toString()}');
    }
  }

  Future<ApiResponse<User>> register(RegisterRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.baseUrl + ApiConstants.register,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final user = User.fromJson(response.data['data']);
        return ApiResponse.success(
          response.data['message'] ?? 'Registration successful',
          user,
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Registration failed',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Registration failed: ${e.toString()}');
    }
  }

  Future<ApiResponse<String>> verifyEmail(VerifyEmailRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.baseUrl + ApiConstants.verifyEmail,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(
          response.data['message'] ?? 'Email verified successfully',
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Email verification failed',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Email verification failed: ${e.toString()}');
    }
  }

  Future<ApiResponse<String>> forgotPassword(ForgotPasswordRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.baseUrl + ApiConstants.forgotPassword,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(
          response.data['message'] ?? 'Password reset email sent',
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Failed to send reset email',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Password reset failed: ${e.toString()}');
    }
  }

  Future<ApiResponse<String>> resetPassword(ResetPasswordRequest request) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.baseUrl + ApiConstants.resetPassword,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(
          response.data['message'] ?? 'Password reset successful',
        );
      } else {
        return ApiResponse.error(
          response.data['message'] ?? 'Password reset failed',
          response.data['error'],
        );
      }
    } catch (e) {
      return ApiResponse.error('Password reset failed: ${e.toString()}');
    }
  }

  Future<ApiResponse<String>> logout() async {
    try {
      final refreshToken = _storageService.getString(StorageKeys.refreshToken);
      
      if (refreshToken != null) {
        await _apiClient.dio.post(
          ApiConstants.baseUrl + ApiConstants.logout,
          data: {'refreshToken': refreshToken},
        );
      }

      // Clear local storage
      await _clearAuthData();
      
      return ApiResponse.success('Logout successful');
    } catch (e) {
      // Clear local storage even if API call fails
      await _clearAuthData();
      return ApiResponse.success('Logout successful');
    }
  }

  Future<void> _saveAuthData(AuthResponse authResponse, bool rememberMe) async {
    await _storageService.setString(StorageKeys.accessToken, authResponse.accessToken);
    await _storageService.setString(StorageKeys.refreshToken, authResponse.refreshToken);
    await _storageService.setObject(StorageKeys.userData, authResponse.user.toJson());
    await _storageService.setBool(StorageKeys.isLoggedIn, true);
    await _storageService.setBool(StorageKeys.rememberMe, rememberMe);
  }

  Future<void> _clearAuthData() async {
    await _storageService.remove(StorageKeys.accessToken);
    await _storageService.remove(StorageKeys.refreshToken);
    await _storageService.remove(StorageKeys.userData);
    await _storageService.setBool(StorageKeys.isLoggedIn, false);
    await _storageService.remove(StorageKeys.rememberMe);
  }

  bool isLoggedIn() {
    return _storageService.getBool(StorageKeys.isLoggedIn);
  }

  User? getCurrentUser() {
    final userData = _storageService.getObject(StorageKeys.userData);
    if (userData != null) {
      return User.fromJson(userData);
    }
    return null;
  }

  String? getAccessToken() {
    return _storageService.getString(StorageKeys.accessToken);
  }

  // Debug method to check auth status
  Future<void> debugAuthStatus() async {
    log('=== DEBUG AUTH STATUS ===');
    log('Is logged in: ${isLoggedIn()}');
    
    final token = getAccessToken();
    if (token != null) {
      log('Access token exists: ${token.substring(0, 20)}...');
      log('Token length: ${token.length}');
    } else {
      log('No access token found');
    }
    
    final user = getCurrentUser();
    if (user != null) {
      log('Current user: ${user.username} (${user.email})');
    } else {
      log('No current user data');
    }
    
    final refreshToken = _storageService.getString(StorageKeys.refreshToken);
    if (refreshToken != null) {
      log('Refresh token exists: ${refreshToken.substring(0, 20)}...');
    } else {
      log('No refresh token found');
    }
    
    log('=== END DEBUG AUTH STATUS ===');
  }
}
