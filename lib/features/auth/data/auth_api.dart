import 'package:dio/dio.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

import '../../../core/network/base_repository.dart';
import '../../../core/network/dio_client.dart';
import 'auth_endpoints.dart';

class AuthApi extends BaseRepository {
  AuthApi([Dio? dio]) : _dio = dio ?? DioClient.dio;
  final Dio _dio;

  Future<RegisterResponse> register(RegisterRequest request) => _post(
    AuthEndpoints.register,
    request.toJson(),
    RegisterResponse.fromJson,
  );

  Future<AuthTokens> login(String email, String password) => _post(
    AuthEndpoints.login,
    {'email': email, 'password': password},
    AuthTokens.fromJson,
  );

  Future<VerifyOtpResponse> google(String idToken) => _post(
    AuthEndpoints.google,
    {'idToken': idToken},
    VerifyOtpResponse.fromJson,
  );

  Future<VerifyOtpResponse> verifyOtp(String email, String otp) => _post(
    AuthEndpoints.verifyOtp,
    {'email': email, 'otp': otp},
    VerifyOtpResponse.fromJson,
  );

  Future<String> resendOtp(String email) => _post(AuthEndpoints.resendOtp, {
    'email': email,
  }, (json) => json['message'] as String? ?? '');

  Future<AuthTokens> refresh(String refreshToken) => _post(
    AuthEndpoints.refresh,
    {'refreshToken': refreshToken},
    (json) => AuthTokens.fromJson(json['tokens'] as Map<String, dynamic>),
  );

  Future<T> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
  ) => execute(() async {
    final response = await _dio.post<Map<String, dynamic>>(path, data: body);
    final json = response.data!;
    return parse(json['data'] ?? json);
  });
}
