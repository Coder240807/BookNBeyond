import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:travel_app/features/auth/data/auth_model.dart';

abstract final class SessionStorage {
  static const _storage = FlutterSecureStorage();
  static const _role = 'userRole';
  static const _services = 'vendorServices';

  static Future<void> saveUser(AuthUser user) async {
    await _storage.write(key: _role, value: user.lastActiveRole ?? '');
    await _storage.write(key: _services, value: user.vendorServices.join(','));
  }

  static Future<String?> readRole() async {
    final role = await _storage.read(key: _role);
    return (role == null || role.isEmpty) ? null : role;
  }

  static Future<List<String>> readServices() async {
    final value = await _storage.read(key: _services);
    return (value == null || value.isEmpty) ? [] : value.split(',');
  }

  static Future<void> clear() async {
    await _storage.delete(key: _role);
    await _storage.delete(key: _services);
  }
}
