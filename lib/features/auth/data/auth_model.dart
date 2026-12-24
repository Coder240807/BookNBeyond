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

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    final t = (json['tokens'] ?? json) as Map<String, dynamic>;
    return AuthTokens(
      accessToken: t['accessToken'] as String,
      refreshToken: t['refreshToken'] as String,
    );
  }
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.isVerified,
    required this.onboardingComplete,
    required this.roles,
    this.lastActiveRole,
    required this.vendorServices,
  });

  final String id, email;
  final bool isVerified, onboardingComplete;
  final List<String> roles;
  final String? lastActiveRole;
  final List<String> vendorServices;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    email: json['email'] as String,
    isVerified: json['isVerified'] as bool? ?? false,
    onboardingComplete: json['onboardingComplete'] as bool? ?? false,
    roles: List<String>.from(json['roles'] as List? ?? const []),
    lastActiveRole: json['lastActiveRole'] as String?,
    vendorServices: List<String>.from(
      json['vendorServices'] as List? ?? const [],
    ),
  );
}

class AuthSession {
  const AuthSession({required this.user, required this.tokens});
  final AuthUser user;
  final AuthTokens tokens;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    tokens: AuthTokens.fromJson(json),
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
