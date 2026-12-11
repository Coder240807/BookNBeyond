abstract final class AuthEndpoints {
  static const _base = '/auth';
  static const logout = '$_base/logout';
  static const register = '$_base/register';
  static const login = '$_base/login'; // assumed path
  static const google = '$_base/google'; // assumed path
  static const refresh = '$_base/refresh'; // assumed path

  static const verifyOtp = '$_base/verify-otp';
  static const resendOtp = '$_base/resend-otp';
  static const forgotPassword = '$_base/forgot-password';
  static const verifyResetOtp = '$_base/verify-reset-otp';
  static const resetPassword = '$_base/reset-password';
}
