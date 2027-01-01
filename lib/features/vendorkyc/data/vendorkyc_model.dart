import 'package:dio/dio.dart';

class VendorApplicationRequest {
  const VendorApplicationRequest({
    required this.documentPath,
    required this.gstIN,
    required this.addressLine,
    required this.city,
    this.documentFileName,
    this.postalCode,
    this.idempotencyKey,
  });

  final String documentPath;
  final String? documentFileName;
  final String gstIN;
  final String addressLine;
  final String city;
  final String? postalCode;
  final String? idempotencyKey;

  Map<String, dynamic> toJson() => {
    'gstin': gstIN,
    'addressLine': addressLine,
    'city': city,
    if (postalCode != null && postalCode!.isNotEmpty) 'postalCode': postalCode,
    if (idempotencyKey != null && idempotencyKey!.isNotEmpty)
      'idempotencyKey': idempotencyKey,
  };

  Future<FormData> toFormData() async {
    final fields = toJson();
    final document = await MultipartFile.fromFile(
      documentPath,
      filename: documentFileName,
    );

    return FormData.fromMap({...fields, 'document': document});
  }
}

class PayoutAccountRequest {
  const PayoutAccountRequest._({
    required this.method,
    required this.accountHolderName,
    required this.otp,
    this.ifscCode,
    this.accountNumber,
    this.upiId,
  });

  factory PayoutAccountRequest.bankAccount({
    required String accountHolderName,
    required String otp,
    required String ifscCode,
    required String accountNumber,
  }) {
    return PayoutAccountRequest._(
      method: 'BANK_ACCOUNT',
      accountHolderName: accountHolderName,
      otp: otp,
      ifscCode: ifscCode,
      accountNumber: accountNumber,
    );
  }

  factory PayoutAccountRequest.upi({
    required String accountHolderName,
    required String otp,
    required String upiId,
  }) {
    return PayoutAccountRequest._(
      method: 'UPI',
      accountHolderName: accountHolderName,
      otp: otp,
      upiId: upiId,
    );
  }

  factory PayoutAccountRequest.fromJson(Map<String, dynamic> json) {
    final method = (json['method'] as String? ?? 'BANK_ACCOUNT').toUpperCase();
    final accountHolderName = json['accountHolderName'] as String? ?? '';
    final otp = json['otp'] as String? ?? '';

    if (method == 'UPI') {
      return PayoutAccountRequest.upi(
        accountHolderName: accountHolderName,
        otp: otp,
        upiId: json['upiId'] as String? ?? '',
      );
    }

    return PayoutAccountRequest.bankAccount(
      accountHolderName: accountHolderName,
      otp: otp,
      ifscCode: json['ifscCode'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
    );
  }

  final String method;
  final String accountHolderName;
  final String otp;
  final String? ifscCode;
  final String? accountNumber;
  final String? upiId;

  Map<String, dynamic> toJson() => {
    'method': method,
    'accountHolderName': accountHolderName,
    'otp': otp,
    if (method == 'BANK_ACCOUNT') ...{
      'ifscCode': ifscCode,
      'accountNumber': accountNumber,
    },
    if (method == 'UPI') 'upiId': upiId,
  };
}

class VendorApplication {
  const VendorApplication({
    required this.id,
    required this.gstin,
    required this.status,
    this.vendorId,
    this.documentKey,
    this.documentMime,
    this.documentSizeBytes,
    this.addressLine,
    this.city,
    this.state,
  });

  final String id;
  final String? vendorId;
  final String gstin;
  final String? documentKey;
  final String? documentMime;
  final int? documentSizeBytes;
  final String? addressLine;
  final String? city;
  final String? state;
  final String status;

  factory VendorApplication.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'] as String?;

    return VendorApplication(
      id: json['id'] as String? ?? '',
      vendorId: json['vendorId'] as String?,
      gstin: json['gstin'] as String? ?? '',
      documentKey: json['documentKey'] as String?,
      documentMime: json['documentMime'] as String?,
      documentSizeBytes: (json['documentSizeBytes'] as num?)?.toInt(),
      addressLine: json['addressLine'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      status: rawStatus?.toUpperCase() ?? 'PENDING',
    );
  }
}

class PayoutStatus {
  const PayoutStatus({
    required this.kycVerified,
    this.payoutStatus,
    this.payoutAccount,
  });

  final bool kycVerified;
  final String? payoutStatus;
  final PayoutAccount? payoutAccount;

  factory PayoutStatus.fromJson(Map<String, dynamic> json) {
    final rawAccount = json['payoutAccount'];

    return PayoutStatus(
      kycVerified: json['kycVerified'] as bool? ?? false,
      payoutStatus: (json['payoutStatus'] as String?)?.toUpperCase(),
      payoutAccount: rawAccount is Map<String, dynamic>
          ? PayoutAccount.fromJson(rawAccount)
          : null,
    );
  }
}

class PayoutAccount {
  const PayoutAccount({
    required this.id,
    required this.vendorId,
    required this.method,
    required this.accountHolderName,
    this.ifscCode,
    this.bankName,
    this.accountLast4,
    this.destinationMask,
    this.verifiedAt,
  });

  final String id;
  final String vendorId;
  final String method;
  final String accountHolderName;
  final String? ifscCode;
  final String? bankName;
  final String? accountLast4;
  final String? destinationMask;
  final DateTime? verifiedAt;

  factory PayoutAccount.fromJson(Map<String, dynamic> json) {
    final rawHolder = json['accountHolderName'] ?? json['account HolderName'];
    final rawVerifiedAt = json['verifiedAt'];

    DateTime? parsedVerifiedAt;
    if (rawVerifiedAt is String && rawVerifiedAt.trim().isNotEmpty) {
      parsedVerifiedAt = DateTime.tryParse(rawVerifiedAt.trim());
    }

    return PayoutAccount(
      id: json['id'] as String? ?? '',
      vendorId: json['vendorId'] as String? ?? '',
      method: (json['method'] as String? ?? '').toUpperCase(),
      accountHolderName: rawHolder is String ? rawHolder : '',
      ifscCode: json['ifscCode'] as String?,
      bankName: json['bankName'] as String?,
      accountLast4: json['accountLast4'] as String?,
      destinationMask: json['destinationMask'] as String?,
      verifiedAt: parsedVerifiedAt,
    );
  }
}
