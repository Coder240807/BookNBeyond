import 'package:dio/dio.dart';
import 'package:travel_app/features/vendorkyc/data/vendorkyc_endpoints.dart';
import 'package:travel_app/features/vendorkyc/data/vendorkyc_model.dart';

import '../../../core/network/base_repository.dart';
import '../../../core/network/dio_client.dart';

class VendorKycApi extends BaseRepository {
  VendorKycApi([Dio? dio]) : _dio = dio ?? DioClient.dio;
  final Dio _dio;

  Future<VendorApplication> submitApplication(
    VendorApplicationRequest request,
  ) async {
    final formData = await request.toFormData();
    return _postMultipart(
      VendorKycEndpoints.application,
      formData,
      (json) => VendorApplication.fromJson(
        (json['application'] as Map<String, dynamic>?) ?? json,
      ),
    );
  }

  Future<void> requestPayoutOtp({String? method}) => _post(
    VendorKycEndpoints.payoutOtp,
    method != null && method.isNotEmpty ? {'method': method} : const {},
    (_) {},
  );

  Future<PayoutStatus> getPayoutStatus() =>
      _get(VendorKycEndpoints.payout, PayoutStatus.fromJson);

  Future<PayoutAccount> savePayoutAccount(PayoutAccountRequest request) => _put(
    VendorKycEndpoints.payout,
    request.toJson(),
    (json) => PayoutAccount.fromJson(
      (json['payoutAccount'] as Map<String, dynamic>?) ?? json,
    ),
  );

  Future<T> _get<T>(String path, T Function(Map<String, dynamic>) parse) =>
      execute(() async {
        final response = await _dio.get(path);
        return parse(_unwrapData(response.data));
      });

  Future<T> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
  ) => execute(() async {
    final response = await _dio.post(path, data: body.isEmpty ? null : body);
    return parse(_unwrapData(response.data));
  });

  Future<T> _postMultipart<T>(
    String path,
    FormData formData,
    T Function(Map<String, dynamic>) parse,
  ) => execute(() async {
    final response = await _dio.post(
      path,
      data: formData,
      options: Options(contentType: Headers.multipartFormDataContentType),
    );
    return parse(_unwrapData(response.data));
  });

  Future<T> _put<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
  ) => execute(() async {
    final response = await _dio.put(path, data: body);
    return parse(_unwrapData(response.data));
  });

  Map<String, dynamic> _unwrapData(Map<String, dynamic>? json) {
    if (json == null) return const {};
    final data = json['data'];
    return data is Map<String, dynamic> ? data : json;
  }
}
