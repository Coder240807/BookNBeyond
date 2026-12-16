Map<String, dynamic> _clean(Map<String, String?> fields) => {
  for (final e in fields.entries)
    if (e.value != null && e.value!.trim().isNotEmpty) e.key: e.value!.trim(),
};

class TravellerOnboardingRequest {
  const TravellerOnboardingRequest({
    this.fullName,
    this.phone,
    this.city,
    this.emergencyContact,
  });

  final String? fullName, phone, city, emergencyContact;

  Map<String, dynamic> toJson() => _clean({
    'fullName': fullName,
    'phone': phone,
    'city': city,
    'emergencyContact': emergencyContact,
  });
}

enum VendorService {
  accommodation,
  cab,
  bus,
  agency;

  String get apiValue => name.toUpperCase();
}

class VendorOnboardingRequest {
  VendorOnboardingRequest({
    required this.businessName,
    required this.phone,
    required this.operatingCity,
    required this.services,
    this.accommodationType,
  }) : assert(services.isNotEmpty, 'Select at least one service');

  final String businessName, phone, operatingCity;
  final List<VendorService> services;
  final String? accommodationType;

  Map<String, dynamic> toJson() => {
    'businessName': businessName.trim(),
    'phone': phone.trim(),
    'operatingCity': operatingCity.trim(),
    'services': [for (final s in services) s.apiValue],
    ..._clean({'accommodationType': accommodationType}),
  };
}
