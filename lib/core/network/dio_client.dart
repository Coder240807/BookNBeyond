import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';

import 'package:travel_app/core/storage/token_storage.dart';
import 'package:travel_app/features/auth/data/auth_endpoints.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

abstract final class DioClient {
  static final Dio dio = _create();
  static Future<String?>? _refreshing;

  static const _publicPaths = [
    AuthEndpoints.register,
    AuthEndpoints.login,
    AuthEndpoints.refresh,
    AuthEndpoints.verifyOtp,
    AuthEndpoints.resendOtp,
    AuthEndpoints.google,
    AuthEndpoints.logout,
  ];

  static BaseOptions _options() => BaseOptions(
    baseUrl: dotenv.get('BASE_URL'),
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
    contentType: Headers.jsonContentType,
  );

  static Dio _create() {
    final client = Dio(_options())
      ..interceptors.add(
        InterceptorsWrapper(onRequest: _onRequest, onError: _onError),
      );

    // Debug only. Prints request and response bodies (including passwords),
    // so remove it or keep it behind kDebugMode before releasing.
    if (kDebugMode) {
      client.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (o) => debugPrint(o.toString()),
        ),
      );
    }
    return client;
  }

  static Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_publicPaths.contains(options.path)) {
      final token = await TokenStorage.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  static Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final options = error.requestOptions;
    final sent = options.headers['Authorization'];

    if (error.response?.statusCode == 401 &&
        sent != null &&
        options.extra['retried'] != true) {
      final current = await TokenStorage.readAccessToken();

      final token = current == null
          ? null
          : sent != 'Bearer $current'
          ? current
          : await refreshToken();

      if (token != null) {
        options.extra['retried'] = true;
        final data = options.data;
        if (data is FormData) options.data = data.clone();
        try {
          return handler.resolve(await dio.fetch(options));
        } on DioException catch (e) {
          return handler.next(e);
        }
      }
    }

    if (kDebugMode) {
      debugPrint(
        '${options.method} ${options.path} -> '
        '${error.response?.statusCode}',
      );
    }
    handler.next(error.copyWith(error: ApiException.fromDioException(error)));
  }

  static Future<String?> refreshToken() =>
      _refreshing ??= _refresh().whenComplete(() {
        _refreshing = null;
      });

  static Future<String?> _refresh() async {
    try {
      final refreshToken = await TokenStorage.readRefreshToken();
      if (refreshToken == null) {
        await expireSession();
        return null;
      }

      final response = await Dio(_options()).post<Map<String, dynamic>>(
        AuthEndpoints.refresh,
        data: {'refreshToken': refreshToken},
      );
      final body = response.data!;
      final payload = (body['data'] ?? body) as Map<String, dynamic>;
      final tokens = AuthTokens.fromJson(
        payload['tokens'] as Map<String, dynamic>,
      );
      await TokenStorage.save(tokens);
      return tokens.accessToken;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) await expireSession();
    } catch (e) {
      debugPrint('Token refresh failed: $e');
    }
    return null;
  }

  static Future<void> expireSession() async {
    await TokenStorage.clear();
    navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (_) => false);
  }
}
