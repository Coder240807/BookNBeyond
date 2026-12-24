import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:travel_app/core/storage/session_storage.dart';
import 'package:travel_app/core/utils/token_claims.dart';

class HomeCubit extends Cubit<String?> {
  HomeCubit() : super(null);

  Future<void> load() async {
    final role =
        await SessionStorage.readRole() ??
        (await TokenClaims.read())['lastActiveRole'] as String?;
    final services = await SessionStorage.readServices();
    if (!isClosed) emit(_greeting(role, services));
  }

  String _greeting(String? role, List<String> services) {
    if (role != 'VENDOR') return 'Welcome to Traveller';
    final name = services.map(_serviceName).whereType<String>().firstOrNull;
    return 'Welcome to ${name ?? 'Vendor'}';
  }

  String? _serviceName(String service) => switch (service) {
    'CAB' || 'BUS' => 'Transportation',
    'ACCOMMODATION' => 'Accommodation',
    'AGENCY' => 'Tour and Travel Agency',
    _ => null,
  };
}
