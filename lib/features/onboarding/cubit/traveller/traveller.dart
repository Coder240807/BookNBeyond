import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/network/api_exception.dart.dart';
import 'package:travel_app/features/auth/validators/validators.dart';
import 'package:travel_app/features/onboarding/data/onboarding_models.dart';
import 'package:travel_app/features/onboarding/data/onboarding_repository.dart';

class TravellerSetupState extends Equatable {
  const TravellerSetupState({
    this.fullName = '',
    this.phone = '',
    this.city = '',
    this.loading = false,
    this.success = false,
    this.error,
  });

  final String fullName, phone, city;
  final bool loading, success;
  final String? error;

  bool get canSubmit =>
      !loading &&
      AuthValidators.fullName(fullName) == null &&
      AuthValidators.phone(phone) == null;

  TravellerSetupState copyWith({
    String? fullName,
    String? phone,
    String? city,
    bool? loading,
    bool success = false,
    String? error,
  }) => TravellerSetupState(
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    city: city ?? this.city,
    loading: loading ?? this.loading,
    success: success,
    error: error,
  );

  @override
  List<Object?> get props => [fullName, phone, city, loading, success, error];
}

class TravellerSetupCubit extends Cubit<TravellerSetupState> {
  TravellerSetupCubit(this._repo) : super(const TravellerSetupState());
  final OnboardingRepository _repo;

  void nameChanged(String v) => emit(state.copyWith(fullName: v));
  void phoneChanged(String v) => emit(state.copyWith(phone: v));
  void cityChanged(String v) => emit(state.copyWith(city: v));

  Future<void> submit() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(loading: true));
    try {
      await _repo.completeTraveller(
        TravellerOnboardingRequest(
          fullName: state.fullName,
          phone: state.phone,
          city: state.city,
        ),
      );
      emit(state.copyWith(loading: false, success: true));
    } on ApiException catch (e) {
      emit(state.copyWith(loading: false, error: e.message));
    } catch (e, stack) {
      addError(e, stack);
      emit(state.copyWith(loading: false, error: 'Something went wrong.'));
    }
  }
}
