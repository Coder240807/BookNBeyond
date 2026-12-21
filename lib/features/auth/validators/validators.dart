import 'package:flutter/widgets.dart';

class AuthValidators {
  AuthValidators._();

  static const minPasswordLength = 8;
  static const maxPasswordLength = 128;

  static final _uppercase = RegExp(r'[A-Z]');
  static final _lowercase = RegExp(r'[a-z]');
  static final _digit = RegExp(r'[0-9]');
  static final _symbol = RegExp(r'[^A-Za-z0-9\s]');
  static final _otp = RegExp(r'^\d{6}$');
  static final _email = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  static String? Function(String?) required(String label) => (value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$label is required.';
    return null;
  };

  static bool hasMinLength(String v) => v.length >= minPasswordLength;
  static bool hasSymbol(String v) => _symbol.hasMatch(v);
  static bool hasUppercase(String v) => _uppercase.hasMatch(v);
  static bool hasLowercase(String v) => _lowercase.hasMatch(v);
  static bool hasNumber(String v) => _digit.hasMatch(v);

  static String? password(String? value, {String fieldName = 'Password'}) {
    final v = value ?? '';
    if (v.isEmpty) return '$fieldName is required.';
    if (!hasMinLength(v) || v.length > maxPasswordLength) {
      return 'Use $minPasswordLength to $maxPasswordLength characters.';
    }
    if (!hasSymbol(v)) return 'Add at least one symbol.';
    if (!hasUppercase(v)) return 'Add at least one uppercase letter.';
    if (!hasLowercase(v)) return 'Add at least one lowercase letter.';
    if (!hasNumber(v)) return 'Add at least one number.';
    return null;
  }

  static String? confirmPassword(String? value, String password) =>
      value == password ? null : "Passwords didn't match!";

  static String? otp(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'OTP is required.';
    return _otp.hasMatch(v) ? null : 'OTP must be exactly 6 digits.';
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required.';
    if (v.length > 255) return 'Email must be at most 255 characters.';
    return _email.hasMatch(v) ? null : 'Enter a valid email address.';
  }

  static final _name = RegExp(r"^[A-Za-z][A-Za-z .'\-]{1,59}$");
  static final _phone = RegExp(r'^(\+\d{1,3}[- ]?)?\d{10}$');

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required.';
    return _name.hasMatch(v) ? null : 'Enter a valid name.';
  }

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    return _phone.hasMatch(v) ? null : 'Invalid phone number!';
  }
}
