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
  const VendorOnboardingRequest({
    this.businessName,
    this.phone,
    this.operatingCity,
    this.services = const [],
    this.accommodationType,
  });

  final String? businessName, phone, operatingCity, accommodationType;
  final List<VendorService> services;

  Map<String, dynamic> toJson() => {
    ..._clean({
      'businessName': businessName,
      'phone': phone,
      'operatingCity': operatingCity,
      'accommodationType': accommodationType,
    }),
    if (services.isNotEmpty) 'services': [for (final s in services) s.apiValue],
  };
}
