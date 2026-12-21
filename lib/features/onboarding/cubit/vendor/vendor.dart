import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/features/onboarding/view/widgets/vendor_card.dart';

class VendorServiceCubit extends Cubit<VendorCardType> {
  VendorServiceCubit() : super(VendorCardType.transportation);

  void select(VendorCardType type) => emit(type);
}
