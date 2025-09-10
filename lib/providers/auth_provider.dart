import 'package:flutter/material.dart';
import '../models/auth_requests.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

enum AuthState { 
  initial, 
  loading, 
  authenticated, 
  unauthenticated, 
  emailVerificationRequired,
  error 
}

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  
  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;

  AuthProvider(this._authService) {
    _checkAuthStatus();
  }

  // Getters
  AuthState get state => _state;
  User? get currentUser => _currentUser;
  User? get user => _currentUser; // Alias for compatibility
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _state == AuthState.authenticated;

  void _checkAuthStatus() {
    if (_authService.isLoggedIn()) {
      _currentUser = _authService.getCurrentUser();
      if (_currentUser != null) {
        _state = AuthState.authenticated;
      } else {
        _state = AuthState.unauthenticated;
      }
    } else {
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String emailOrUsername, String password, {bool rememberMe = false}) async {
    _setLoading(true);
    _clearError();

    try {
      final request = LoginRequest(
        emailOrUsername: emailOrUsername,
        password: password,
        rememberMe: rememberMe,
      );

      final response = await _authService.login(request);

      if (response.success && response.data != null) {
        _currentUser = response.data!.user;
        _state = AuthState.authenticated;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _state = AuthState.unauthenticated;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Login failed: ${e.toString()}');
      _state = AuthState.error;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(String username, String email, String password, String fullName, {String? bio}) async {
    _setLoading(true);
    _clearError();

    try {
      final request = RegisterRequest(
        username: username,
        email: email,
        password: password,
        fullName: fullName,
        bio: bio,
      );

      final response = await _authService.register(request);

      if (response.success && response.data != null) {
        _state = AuthState.emailVerificationRequired;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _state = AuthState.error;
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Registration failed: ${e.toString()}');
      _state = AuthState.error;
      _setLoading(false);
      return false;
    }
  }

  Future<bool> verifyEmail(String token, String otpCode) async {
    _setLoading(true);
    _clearError();

    try {
      final request = VerifyEmailRequest(token: token, otpCode: otpCode);
      final response = await _authService.verifyEmail(request);

      if (response.success) {
        _state = AuthState.unauthenticated;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Email verification failed: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      final request = ForgotPasswordRequest(email: email);
      final response = await _authService.forgotPassword(request);

      if (response.success) {
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Password reset failed: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> resetPassword(String token, String otpCode, String newPassword, String confirmPassword) async {
    _setLoading(true);
    _clearError();

    try {
      final request = ResetPasswordRequest(
        token: token,
        otpCode: otpCode,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      final response = await _authService.resetPassword(request);

      if (response.success) {
        _state = AuthState.unauthenticated;
        _setLoading(false);
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError('Password reset failed: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    
    try {
      await _authService.logout();
      _currentUser = null;
      _state = AuthState.unauthenticated;
    } catch (e) {
      // Even if logout fails, clear local state
      _currentUser = null;
      _state = AuthState.unauthenticated;
    }
    
    _setLoading(false);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _state = AuthState.error;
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
