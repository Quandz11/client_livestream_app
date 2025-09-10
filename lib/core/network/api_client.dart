import 'package:dio/dio.dart';
import '../storage/storage_service.dart';
import '../constants/storage_keys.dart';
import 'dart:developer';

class ApiClient {
  static ApiClient? _instance;
  late Dio _dio;
  late StorageService _storageService;

  static Future<ApiClient> getInstance() async {
    if (_instance == null) {
      _instance = ApiClient._internal();
      await _instance!._initialize();
    }
    return _instance!;
  }

  ApiClient._internal();

  Future<void> _initialize() async {
    _storageService = await StorageService.getInstance();
    _dio = Dio();
    
    // Configure timeout settings for physical devices
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
    _dio.options.sendTimeout = const Duration(seconds: 10);
    
    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          log('Making request to: ${options.uri}');
          // Add auth token to headers
          final token = _storageService.getString(StorageKeys.accessToken);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            log('Added auth token: ${token.substring(0, 20)}...');
          }
          options.headers['Content-Type'] = 'application/json';
          handler.next(options);
        },
        onResponse: (response, handler) {
          log('Response received: ${response.statusCode}');
          handler.next(response);
        },
        onError: (error, handler) {
          log('Request error: ${error.type} - ${error.message}');
          if (error.type == DioExceptionType.connectionTimeout) {
            log('Connection timeout - check if backend is accessible from device');
          }
          // Handle token expiry
          if (error.response?.statusCode == 401) {
            // TODO: Implement token refresh logic
            _handleUnauthorized();
          }
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  void _handleUnauthorized() {
    // Clear tokens and redirect to login
    _storageService.remove(StorageKeys.accessToken);
    _storageService.remove(StorageKeys.refreshToken);
    _storageService.remove(StorageKeys.userData);
    _storageService.setBool(StorageKeys.isLoggedIn, false);
  }

  void setAuthToken(String token) {
    _storageService.setString(StorageKeys.accessToken, token);
  }

  void clearAuthToken() {
    _storageService.remove(StorageKeys.accessToken);
  }
}
