class AuthValidators {
  AuthValidators._();

  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'[0-9]');
  static final RegExp _usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
  static final RegExp _otpRegex = RegExp(r'^\d{6}$');
  static final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+$",
  );

  static String? password(String? value, {String fieldName = 'Password'}) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required.';
    }
    if (value.length < 8 || value.length > 128) {
      return '$fieldName must be between 8 and 128 characters.';
    }
    if (!_uppercaseRegex.hasMatch(value)) {
      return '$fieldName must include at least one uppercase letter.';
    }
    if (!_lowercaseRegex.hasMatch(value)) {
      return '$fieldName must include at least one lowercase letter.';
    }
    if (!_digitRegex.hasMatch(value)) {
      return '$fieldName must include at least one number.';
    }
    return null;
  }

  static String? username(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.length < 3 || trimmed.length > 30) {
      return 'Username must be between 3 and 30 characters.';
    }
    if (!_usernameRegex.hasMatch(trimmed)) {
      return 'Username can only contain letters, numbers, and underscores.';
    }
    return null;
  }

  static String? otp(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'OTP is required.';
    }
    if (!_otpRegex.hasMatch(trimmed)) {
      return 'OTP must be exactly 6 digits.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email is required.';
    }
    if (trimmed.length > 255) {
      return 'Email must be at most 255 characters.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }
}
