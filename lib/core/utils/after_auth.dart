import 'package:travel_app/app/app_routes.dart';
import 'package:travel_app/core/storage/session_storage.dart';
import 'package:travel_app/core/utils/token_claims.dart';

Future<String> resolveAfterAuthRoute() async {
  final claims = await TokenClaims.read();
  if (claims['onboardingComplete'] != true) return AppRoutes.selectRole;

  final role =
      await SessionStorage.readRole() ?? claims['lastActiveRole'] as String?;
  final services = await SessionStorage.readServices();

  if (role == 'VENDOR' && services.isEmpty) return AppRoutes.vendorOnboarding;

  return AppRoutes.home;
}
