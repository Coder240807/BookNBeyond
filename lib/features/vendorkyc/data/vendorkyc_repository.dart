import 'package:travel_app/features/vendorkyc/data/vendorkyc_api.dart';
import 'package:travel_app/features/vendorkyc/data/vendorkyc_model.dart';

class VendorKycRepository {
  VendorKycRepository({VendorKycApi? api}) : _api = api ?? VendorKycApi();

  final VendorKycApi _api;

  Future<VendorApplication> submitApplication(
    VendorApplicationRequest request,
  ) async {
    final normalized = VendorApplicationRequest(
      documentPath: request.documentPath.trim(),
      documentFileName: request.documentFileName?.trim(),
      gstIN: request.gstIN.trim().toUpperCase(),
      addressLine: request.addressLine.trim(),
      city: request.city.trim(),
      postalCode: request.postalCode?.trim(),
      idempotencyKey: request.idempotencyKey?.trim(),
    );

    if (normalized.documentPath.isEmpty) {
      throw ArgumentError.value(
        request.documentPath,
        'documentPath',
        'Please select a KYC document.',
      );
    }

    return _api.submitApplication(normalized);
  }

  Future<void> requestPayoutOtp({String? method}) {
    final normalizedMethod = method?.trim().toUpperCase();
    return _api.requestPayoutOtp(
      method: (normalizedMethod == null || normalizedMethod.isEmpty)
          ? null
          : normalizedMethod,
    );
  }

  Future<PayoutStatus> getPayoutStatus() => _api.getPayoutStatus();

  Future<PayoutAccount> savePayoutAccount(PayoutAccountRequest request) {
    final method = request.method.trim().toUpperCase();
    final holder = request.accountHolderName.trim();
    final otp = request.otp.trim();

    final normalized = method == 'UPI'
        ? PayoutAccountRequest.upi(
            accountHolderName: holder,
            otp: otp,
            upiId: (request.upiId ?? '').trim(),
          )
        : PayoutAccountRequest.bankAccount(
            accountHolderName: holder,
            otp: otp,
            ifscCode: (request.ifscCode ?? '').trim().toUpperCase(),
            accountNumber: (request.accountNumber ?? '').trim(),
          );

    return _api.savePayoutAccount(normalized);
  }
}
