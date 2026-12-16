import 'package:dio/dio.dart';
import 'package:travel_app/core/network/base_repository.dart';
import 'package:travel_app/core/network/dio_client.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

import 'onboarding_endpoints.dart';
import 'onboarding_models.dart';

class OnboardingApi extends BaseRepository {
  OnboardingApi([Dio? dio]) : _dio = dio ?? DioClient.dio;
  final Dio _dio;

  Future<AuthSession> traveller(TravellerOnboardingRequest request) =>
      _post(OnboardingEndpoints.traveller, request.toJson());

  Future<AuthSession> vendor(VendorOnboardingRequest request) =>
      _post(OnboardingEndpoints.vendor, request.toJson());

  Future<AuthSession> _post(String path, Map<String, dynamic> body) => execute(
    () async {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      final json = response.data!;
      return AuthSession.fromJson(json['data'] ?? json);
    },
  );
}
