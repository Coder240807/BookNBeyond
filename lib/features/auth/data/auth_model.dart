class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    this.username,
  });

  final String email;
  final String password;
  final String? username;

  Map<String, dynamic> toJson() => {
    'email': email,
    'password': password,
    if (username != null && username!.isNotEmpty) 'username': username,
  };
}

class RegisterResponse {
  const RegisterResponse({required this.email});
  final String email;

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      RegisterResponse(email: json['email'] as String);
}

class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});
  final String accessToken;
  final String refreshToken;

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );
}

class AuthUser {
  const AuthUser({required this.onboardingComplete});
  final bool onboardingComplete;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    onboardingComplete: json['onboardingComplete'] as bool? ?? false,
  );
}

class VerifyOtpResponse {
  const VerifyOtpResponse({required this.user, required this.tokens});
  final AuthUser user;
  final AuthTokens tokens;

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) =>
      VerifyOtpResponse(
        user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
        tokens: AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
      );
}
