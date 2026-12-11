import 'package:travel_app/core/storage/token_storage.dart';
import 'package:travel_app/features/auth/data/auth_api.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

class AuthRepository {
  AuthRepository([AuthApi? api]) : _api = api ?? AuthApi();
  final AuthApi _api;

  Future<RegisterResponse> register(RegisterRequest request) =>
      _api.register(request);

  Future<bool> hasSession() async =>
      await TokenStorage.readRefreshToken() != null;

  Future<void> logout() => TokenStorage.clear();

  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    final tokens = await _api.login(identifier, password);
    await TokenStorage.save(tokens);
  }
}
