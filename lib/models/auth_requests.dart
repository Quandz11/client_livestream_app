class LoginRequest {
  final String emailOrUsername;
  final String password;
  final bool rememberMe;

  LoginRequest({
    required this.emailOrUsername,
    required this.password,
    this.rememberMe = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'emailOrUsername': emailOrUsername,
      'password': password,
      'rememberMe': rememberMe,
    };
  }
}

class RegisterRequest {
  final String username;
  final String email;
  final String password;
  final String fullName;
  final String? bio;

  RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
    this.bio,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'fullName': fullName,
      'bio': bio,
    };
  }
}

class VerifyEmailRequest {
  final String token;
  final String otpCode;

  VerifyEmailRequest({
    required this.token,
    required this.otpCode,
  });

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'otpCode': otpCode,
    };
  }
}

class ForgotPasswordRequest {
  final String email;

  ForgotPasswordRequest({required this.email});

  Map<String, dynamic> toJson() {
    return {'email': email};
  }
}

class ResetPasswordRequest {
  final String token;
  final String otpCode;
  final String newPassword;
  final String confirmPassword;

  ResetPasswordRequest({
    required this.token,
    required this.otpCode,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'otpCode': otpCode,
      'newPassword': newPassword,
      'confirmPassword': confirmPassword,
    };
  }
}
