import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/features/onboarding/view/widgets/vendor_card.dart';

/// State is the service on the centre card. No API call here: the vendor
/// API runs once, from the final Transportation or Accommodation form.
class VendorServiceCubit extends Cubit<VendorCardType> {
  VendorServiceCubit() : super(VendorCardType.transportation);

  void select(VendorCardType type) => emit(type);
}
