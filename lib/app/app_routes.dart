import 'package:travel_app/features/auth/data/auth_model.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/home';
}

extension AuthUserRoute on AuthUser {
  String get homeRoute => AppRoutes.home;
}
