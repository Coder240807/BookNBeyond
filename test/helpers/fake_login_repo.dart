import 'package:travel_app/features/auth/data/auth_model.dart';
import 'package:travel_app/features/auth/data/auth_repository.dart';

class FakeLoginRepo implements AuthRepository {
  bool shouldSucceed = true;
  Object errorToThrow = Exception('Invalid Credentials');

  @override
  Future<RegisterResponse> register(RegisterRequest request) async =>
      throw UnimplementedError();

  @override
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    if (!shouldSucceed) {
      throw errorToThrow;
    }
    throw UnimplementedError();
  }

  @override
  Future<bool> verifyOtp({required String email, required String otp}) async =>
      throw UnimplementedError();

  @override
  Future<bool?> signInWithGoogle() async => throw UnimplementedError();

  @override
  Future<void> sendResetOtp(String email) async => throw UnimplementedError();

  @override
  Future<String> verifyResetOtp({
    required String email,
    required String otp,
  }) async => throw UnimplementedError();

  @override
  Future<void> refreshSession() async => throw UnimplementedError();

  @override
  Future<bool> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async => throw UnimplementedError();

  @override
  Future<bool> restoreSession() async => throw UnimplementedError();

  @override
  Future<void> resendOtp(String email) async => throw UnimplementedError();

  @override
  Future<bool> hasSession() async => throw UnimplementedError();

  @override
  Future<void> logout() async => throw UnimplementedError();
}
