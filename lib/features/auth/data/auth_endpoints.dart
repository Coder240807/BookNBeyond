abstract final class AuthEndpoints {
  static const _base = '/auth';

  static const register = '$_base/register';
  static const login = '$_base/login'; // assumed path
  static const refresh = '$_base/refresh'; // assumed path
}
