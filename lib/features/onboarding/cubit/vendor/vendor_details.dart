import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/validators/validators.dart';
import 'package:travel_app/features/onboarding/data/onboarding_models.dart';
import 'package:travel_app/features/onboarding/data/onboarding_repository.dart';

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
    this.loading = false,
    this.success = false,
    this.error,
  });

  final String primary, phone, city;
  final bool canSubmit, loading, success;
  final String? error;

  VendorDetails get details =>
      VendorDetails(primary: primary, phone: phone, city: city);

  VendorDetailsState copyWith({
    String? primary,
    String? phone,
    String? city,
    bool? canSubmit,
    bool? loading,
    bool success = false,
    String? error,
  }) => VendorDetailsState(
    primary: primary ?? this.primary,
    phone: phone ?? this.phone,
    city: city ?? this.city,
    canSubmit: canSubmit ?? this.canSubmit,
    loading: loading ?? this.loading,
    success: success,
    error: error,
  );

  @override
  List<Object?> get props => [
    primary,
    phone,
    city,
    canSubmit,
    loading,
    success,
    error,
  ];
}

class VendorDetailsCubit extends Cubit<VendorDetailsState> {
  VendorDetailsCubit(this._primaryValidator, this._repo, this._toRequest)
    : super(const VendorDetailsState());

  final String? Function(String?) _primaryValidator;
  final OnboardingRepository _repo;
  final VendorOnboardingRequest Function(VendorDetails) _toRequest;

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

  Future<void> submit() async {
    if (!state.canSubmit || state.loading) return;
    emit(state.copyWith(loading: true));
    try {
      await _repo.completeVendor(_toRequest(state.details));
      emit(state.copyWith(loading: false, success: true));
    } on ApiException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    } catch (e, stack) {
      addError(e, stack);
      emit(state.copyWith(loading: false, error: 'Something went wrong.'));
    }
  }
}
