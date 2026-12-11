import 'package:dio/dio.dart';
import 'package:travel_app/core/network/base_repository.dart';
import 'package:travel_app/core/network/dio_client.dart';
import 'package:travel_app/features/auth/data/auth_endpoints.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

class AuthApi extends BaseRepository {
  AuthApi([Dio? dio]) : _dio = dio ?? DioClient.dio;
  final Dio _dio;

  Future<RegisterResponse> register(RegisterRequest request) =>
      execute(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          AuthEndpoints.register,
          data: request.toJson(),
        );
        return RegisterResponse.fromJson(response.data!);
      });

  Future<AuthTokens> login(String identifier, String password) =>
      execute(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          AuthEndpoints.login,
          data: {'email': identifier, 'password': password},
        );
        final body = response.data!;
        return AuthTokens.fromJson(body['data'] ?? body);
      });
}
