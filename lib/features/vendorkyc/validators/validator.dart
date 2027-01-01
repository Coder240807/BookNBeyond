class KYCvalidator {
  KYCvalidator._();
}

class VendorKycValidationResult {
  const VendorKycValidationResult._(this.errors);

  const VendorKycValidationResult.valid() : errors = const {};

  factory VendorKycValidationResult.invalid(Map<String, String> errors) =>
      VendorKycValidationResult._(Map.unmodifiable(errors));

  final Map<String, String> errors;

  bool get isValid => errors.isEmpty;

  String? errorFor(String field) => errors[field];

  String get summary => errors.values.join('\n');
}

abstract final class VendorKycValidators {
  static const int maxDocumentBytes = 5 * 1024 * 1024; // 5 MB

  static final RegExp _gstinFormatRegex = RegExp(
    r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
  );

  static final RegExp _ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');

  static final RegExp _upiRegex = RegExp(r'^[a-z0-9._-]{2,64}@[a-z]{2,32}$');

  static final RegExp _accountNumberRegex = RegExp(r'^[0-9]{9,18}$');
  static final RegExp _otpRegex = RegExp(r'^[0-9]{6}$');
  static final RegExp _postalCodeRegex = RegExp(r'^[1-9][0-9]{5}$');

  static const Set<String> _allowedExtensions = {
    '.pdf',
    '.jpg',
    '.jpeg',
    '.png',
  };

  static const String _gstinCharset = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  static bool isValidGstinChecksum(String gstin) {
    if (gstin.length != 15) return false;
    var factor = 1;
    var sum = 0;
    const mod = 36;

    for (var i = 0; i < 14; i++) {
      final codePoint = _gstinCharset.indexOf(gstin[i]);
      if (codePoint < 0) return false;
      final addend = factor * codePoint;
      factor = (factor == 2) ? 1 : 2;
      sum += (addend ~/ mod) + (addend % mod);
    }

    final remainder = sum % mod;
    final checkCodePoint = (mod - remainder) % mod;
    return gstin[14] == _gstinCharset[checkCodePoint];
  }

  static String? validateDocumentPath(String? path, {int? fileSizeBytes}) {
    final value = path?.trim() ?? '';
    if (value.isEmpty) return 'Please select a KYC document.';

    final lower = value.toLowerCase();
    final hasAllowedExt = _allowedExtensions.any(lower.endsWith);
    if (!hasAllowedExt) {
      return 'Document must be a PDF, JPG, JPEG, or PNG file.';
    }

    if (fileSizeBytes != null && fileSizeBytes > maxDocumentBytes) {
      return 'Document size must be 5 MB or less.';
    }

    return null;
  }

  static String? validateGstin(String? gstin) {
    final value = (gstin ?? '').trim().toUpperCase();
    if (value.isEmpty) return 'GSTIN is required.';
    if (value.length != 15 || !_gstinFormatRegex.hasMatch(value)) {
      return 'Enter a valid 15-character GSTIN.';
    }
    if (!isValidGstinChecksum(value)) {
      return 'GSTIN checksum is invalid.';
    }
    return null;
  }

  static String? validateAddressLine(String? address) {
    final value = (address ?? '').trim();
    if (value.isEmpty) return 'Address is required.';
    if (value.length < 3 || value.length > 200) {
      return 'Address must be between 3 and 200 characters.';
    }
    return null;
  }

  static String? validateCity(String? city) {
    final value = (city ?? '').trim();
    if (value.isEmpty) return 'City is required.';
    if (value.length < 2 || value.length > 100) {
      return 'City must be between 2 and 100 characters.';
    }
    return null;
  }

  static String? validatePostalCode(
    String? postalCode, {
    bool required = false,
  }) {
    final value = (postalCode ?? '').trim();
    if (value.isEmpty) {
      return required ? 'PIN code is required.' : null;
    }
    if (!_postalCodeRegex.hasMatch(value)) {
      return 'Enter a valid 6-digit PIN code.';
    }
    return null;
  }

  static String? validateAccountHolderName(String? name) {
    final value = (name ?? '').trim();
    if (value.isEmpty) return 'Account holder name is required.';
    if (value.length < 2) return 'Enter a valid account holder name.';
    return null;
  }

  static String? validateOtp(String? otp) {
    final value = (otp ?? '').trim();
    if (value.isEmpty) return 'OTP is required.';
    if (!_otpRegex.hasMatch(value)) return 'Enter a valid 6-digit OTP.';
    return null;
  }

  static String? validateUpiId(String? upiId) {
    final value = (upiId ?? '').trim().toLowerCase();
    if (value.isEmpty) return 'UPI ID is required.';
    if (!_upiRegex.hasMatch(value)) {
      return 'Enter a valid UPI ID (e.g. name@bank).';
    }
    return null;
  }

  static String? validateIfsc(String? ifsc) {
    final value = (ifsc ?? '').trim().toUpperCase();
    if (value.isEmpty) return 'IFSC code is required.';
    if (!_ifscRegex.hasMatch(value)) {
      return 'Enter a valid 11-character IFSC code.';
    }
    return null;
  }

  static String? validateAccountNumber(String? accountNumber) {
    final value = (accountNumber ?? '').trim();
    if (value.isEmpty) return 'Account number is required.';
    if (!_accountNumberRegex.hasMatch(value)) {
      return 'Enter a valid 9 to 18-digit account number.';
    }
    if (RegExp(r'^0+$').hasMatch(value)) {
      return 'Account number cannot be all zeros.';
    }
    return null;
  }

  static VendorKycValidationResult validateApplication({
    required String documentPath,
    int? documentSizeBytes,
    required String gstIN,
    required String addressLine,
    required String city,
    String? postalCode,
    bool requirePostalCode = false,
  }) {
    final errors = <String, String>{};

    void add(String key, String? message) {
      if (message != null) errors[key] = message;
    }

    add(
      'documentPath',
      validateDocumentPath(documentPath, fileSizeBytes: documentSizeBytes),
    );
    add('gstIN', validateGstin(gstIN));
    add('addressLine', validateAddressLine(addressLine));
    add('city', validateCity(city));
    add(
      'postalCode',
      validatePostalCode(postalCode, required: requirePostalCode),
    );

    return errors.isEmpty
        ? const VendorKycValidationResult.valid()
        : VendorKycValidationResult.invalid(errors);
  }

  static VendorKycValidationResult validatePayoutAccount({
    required String method,
    required String accountHolderName,
    required String otp,
    String? upiId,
    String? ifscCode,
    String? accountNumber,
  }) {
    final errors = <String, String>{};
    final normalizedMethod = method.trim().toUpperCase();

    void add(String key, String? message) {
      if (message != null) errors[key] = message;
    }

    add('accountHolderName', validateAccountHolderName(accountHolderName));
    add('otp', validateOtp(otp));

    if (normalizedMethod == 'UPI') {
      add('upiId', validateUpiId(upiId));
    } else if (normalizedMethod == 'BANK_ACCOUNT') {
      add('ifscCode', validateIfsc(ifscCode));
      add('accountNumber', validateAccountNumber(accountNumber));
    } else {
      errors['method'] = 'Select a valid payout method.';
    }

    return errors.isEmpty
        ? const VendorKycValidationResult.valid()
        : VendorKycValidationResult.invalid(errors);
  }
}
