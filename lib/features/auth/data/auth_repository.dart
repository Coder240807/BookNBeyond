import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

import '../../../core/storage/session_storage.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_api.dart';
import 'google_oauth.dart';

class AuthRepository {
  AuthRepository([AuthApi? api]) : _api = api ?? AuthApi();
  final AuthApi _api;
  final _google = GoogleOAuth();

  Future<RegisterResponse> register(RegisterRequest request) =>
      _api.register(request);

  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    final session = await _api.login(identifier, password);
    await TokenStorage.save(session.tokens);
    await SessionStorage.saveUser(session.user);
    return session;
  }

  Future<bool> verifyOtp({required String email, required String otp}) async {
    final res = await _api.verifyOtp(email, otp);
    await TokenStorage.save(res.tokens);
    await SessionStorage.saveUser(res.user);
    return res.user.onboardingComplete;
  }

  Future<bool?> signInWithGoogle() async {
    final idToken = await _google.authorize();
    if (idToken == null) return null;
    final res = await _api.google(idToken);
    await TokenStorage.save(res.tokens);
    await SessionStorage.saveUser(res.user);
    return res.user.onboardingComplete;
  }

  Future<void> sendResetOtp(String email) => _api.forgotPassword(email);

  Future<String> verifyResetOtp({required String email, required String otp}) =>
      _api.verifyResetOtp(email, otp);

  Future<void> refreshSession() async {
    final token = await TokenStorage.readRefreshToken();
    if (token == null) {
      throw ApiException(success: false, message: 'Session expired.');
    }
    await TokenStorage.save(await _api.refresh(token));
  }

  Future<bool> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    final res = await _api.resetPassword(resetToken, newPassword);
    await TokenStorage.save(res.tokens);
    await SessionStorage.saveUser(res.user);
    return res.user.onboardingComplete;
  }

  Future<bool> restoreSession() async {
    if (await TokenStorage.readRefreshToken() == null) return false;
    try {
      await refreshSession();
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 400 || e.statusCode == 401 || e.statusCode == 403) {
        await TokenStorage.clear();
        await SessionStorage.clear();
        return false;
      }
      rethrow;
    }
  }

  Future<void> resendOtp(String email) => _api.resendOtp(email);

  Future<bool> hasSession() async =>
      await TokenStorage.readRefreshToken() != null;

  Future<void> logout() async {
    try {
      final token = await TokenStorage.readRefreshToken();
      if (token != null) await _api.logout(token);
    } catch (_) {
    } finally {
      await TokenStorage.clear();
      await SessionStorage.clear();
    }
  }
}
