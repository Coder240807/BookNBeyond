import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

abstract final class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _access = 'accessToken';
  static const _refresh = 'refreshToken';

  static Future<String?> readAccessToken() => _storage.read(key: _access);
  static Future<String?> readRefreshToken() => _storage.read(key: _refresh);

  static Future<void> save(AuthTokens tokens) async {
    await _storage.write(key: _access, value: tokens.accessToken);
    await _storage.write(key: _refresh, value: tokens.refreshToken);
  }

  static Future<void> clear() async {
    await _storage.delete(key: _access);
    await _storage.delete(key: _refresh);
  }
}
