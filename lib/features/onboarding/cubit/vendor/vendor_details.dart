import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/features/auth/validators/validators.dart';

class VendorDetails {
  const VendorDetails({
    required this.primary,
    required this.phone,
    required this.city,
  });

  final String primary, phone, city;
}

class VendorDetailsState extends Equatable {
  const VendorDetailsState({
    this.primary = '',
    this.phone = '',
    this.city = '',
    this.canSubmit = false,
  });

  final String primary, phone, city;
  final bool canSubmit;

  VendorDetails get details =>
      VendorDetails(primary: primary, phone: phone, city: city);

  VendorDetailsState copyWith({
    String? primary,
    String? phone,
    String? city,
    bool? canSubmit,
  }) => VendorDetailsState(
    primary: primary ?? this.primary,
    phone: phone ?? this.phone,
    city: city ?? this.city,
    canSubmit: canSubmit ?? this.canSubmit,
  );

  @override
  List<Object?> get props => [primary, phone, city, canSubmit];
}

class VendorDetailsCubit extends Cubit<VendorDetailsState> {
  VendorDetailsCubit(this._primaryValidator)
    : super(const VendorDetailsState());

  final String? Function(String?) _primaryValidator;

  void primaryChanged(String v) => _update(primary: v);
  void phoneChanged(String v) => _update(phone: v);
  void cityChanged(String v) => _update(city: v);

  void _update({String? primary, String? phone, String? city}) {
    final next = state.copyWith(primary: primary, phone: phone, city: city);
    emit(
      next.copyWith(
        canSubmit:
            _primaryValidator(next.primary) == null &&
            AuthValidators.phone(next.phone) == null,
      ),
    );
  }
}
