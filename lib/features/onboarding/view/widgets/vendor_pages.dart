import 'package:flutter/material.dart';
import 'package:travel_app/features/auth/validators/validators.dart';
import 'package:travel_app/features/onboarding/cubit/vendor/vendor_details.dart';
import 'package:travel_app/features/onboarding/view/vendor_details_page.dart';
import 'package:travel_app/features/onboarding/view/widgets/vendor_card.dart';

const accommodationTypes = ['Hotel'];

void openVendorDetailsPage(BuildContext context, VendorCardType type) {
  final Widget page = switch (type) {
    VendorCardType.transportation => const TransportationPage(),
    VendorCardType.toursAndTravel => const AccommodationPage(),
    VendorCardType.agency => const AgencyPage(),
  };

  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

void _notConnected(BuildContext context, VendorDetails details) =>
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Not connected to the vendor API yet.')),
    );

class TransportationPage extends StatelessWidget {
  const TransportationPage({super.key});

  @override
  Widget build(BuildContext context) => const VendorDetailsPage(
    title: 'Transportation',
    primaryLabel: 'Driver Name',
    primaryHint: 'Enter driver name',
    primaryValidator: AuthValidators.fullName,
    onContinue: _notConnected,
  );
}

class AccommodationPage extends StatelessWidget {
  const AccommodationPage({super.key});

  @override
  Widget build(BuildContext context) => VendorDetailsPage(
    title: 'Accommodation',
    primaryLabel: 'Accommodation Type',
    primaryHint: 'Select accommodation type',
    primaryValidator: AuthValidators.required('Accommodation type'),
    options: accommodationTypes,
    onContinue: _notConnected,
  );
}

class AgencyPage extends StatelessWidget {
  const AgencyPage({super.key});

  @override
  Widget build(BuildContext context) => VendorDetailsPage(
    title: 'Tour and Travel Agency',
    primaryLabel: 'Agency Name',
    primaryHint: 'Enter agency name',
    primaryValidator: AuthValidators.required('Agency name'),
    onContinue: _notConnected,
  );
}
