import 'dart:convert';

import 'package:travel_app/core/storage/token_storage.dart';

abstract final class TokenClaims {
  static Future<Map<String, dynamic>> read() async {
    try {
      final token = await TokenStorage.readAccessToken();
      final payload = token!.split('.')[1];
      return jsonDecode(
        utf8.decode(base64Url.decode(base64.normalize(payload))),
      ) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  static Future<bool> onboardingComplete() async =>
      (await read())['onboardingComplete'] == true;
}
