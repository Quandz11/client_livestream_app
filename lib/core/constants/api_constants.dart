class ApiConstants {
  // Base URL for different environments
  static const String _emulatorBaseUrl = 'http://10.0.2.2:8080/api/v1';
  static const String _physicalDeviceBaseUrl = 'http://192.168.1.4:8080/api/v1';
  
  // Auto-detect environment and use appropriate URL
  static String get baseUrl {
    // You can also use Platform.isAndroid and check for emulator
    // For now, let's use the physical device URL as default
    return _physicalDeviceBaseUrl;
  }
  
  // Alternative: Manual configuration
  static const bool usePhysicalDevice = true;
  static String get baseUrlManual => usePhysicalDevice ? _physicalDeviceBaseUrl : _emulatorBaseUrl;
  
  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyEmail = '/auth/verify-email';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String resendVerification = '/auth/resend-verification';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';
  
  // User endpoints
  static const String userProfile = '/users/profile';
  static const String updateProfile = '/users/profile';
  static const String getUserById = '/users';
  static const String followUser = '/users/{id}/follow';
  static const String unfollowUser = '/users/{id}/follow';
  static const String getFollowers = '/users/{id}/followers';
  static const String getFollowing = '/users/{id}/following';
  static const String searchUsers = '/users/search';
  static const String blockUser = '/users/block/{id}';
  static const String unblockUser = '/users/unblock/{id}';
  
  // Payment endpoints
  static const String paymentBalance = '/payments/balance';
  static const String paymentTopup = '/payments/topup';
  static const String paymentWithdraw = '/payments/withdraw';
  static const String paymentTransactions = '/payments/transactions';
  static const String paymentStatistics = '/payments/statistics';
  static const String paymentMethods = '/payments/methods';
  static const String paymentVerify = '/payments/verify';
  static const String paymentVnpayCallback = '/payments/vnpay/callback';
}
