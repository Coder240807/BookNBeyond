import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';

class GoogleOAuth {
  Future<String?> authorize() async {
    final os = defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';
    final clientId = dotenv.get('GOOGLE_${os}_CLIENT_ID');
    final redirectUri = dotenv.get('GOOGLE_${os}_CALLBACK_URL');
    final state = _random(16);
    final verifier = _random(32);
    final challenge = _encode(sha256.convert(ascii.encode(verifier)).bytes);

    final url = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'response_type': 'code',
      'scope': 'openid email profile',
      'state': state,
      'code_challenge': challenge,
      'code_challenge_method': 'S256',
    });

    try {
      final result = await FlutterWebAuth2.authenticate(
        url: url.toString(),
        callbackUrlScheme: Uri.parse(redirectUri).scheme,
      );
      final params = Uri.parse(result).queryParameters;

      if (params['state'] != state) throw _error('State mismatch. Try again.');
      if (params['error'] == 'access_denied') return null;
      final code = params['code'];
      if (code == null) throw _error('Google sign in failed.');

      return await _exchangeForIdToken(
        code: code,
        verifier: verifier,
        clientId: clientId,
        redirectUri: redirectUri,
      );
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') return null;
      throw _error('Google sign in failed.');
    }
  }

  Future<String> _exchangeForIdToken({
    required String code,
    required String verifier,
    required String clientId,
    required String redirectUri,
  }) async {
    try {
      final res = await Dio().post<Map<String, dynamic>>(
        'https://oauth2.googleapis.com/token',
        data: {
          'client_id': clientId,
          'code': code,
          'code_verifier': verifier,
          'redirect_uri': redirectUri,
          'grant_type': 'authorization_code',
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final idToken = res.data?['id_token'] as String?;
      if (idToken == null) throw _error('Google sign in failed.');
      return idToken;
    } on DioException {
      throw _error('Google sign in failed.');
    }
  }

  String _encode(List<int> bytes) => base64UrlEncode(bytes).replaceAll('=', '');

  String _random(int length) {
    final random = Random.secure();
    return _encode(List.generate(length, (_) => random.nextInt(256)));
  }

  ApiException _error(String message) =>
      ApiException(success: false, message: message);
}
