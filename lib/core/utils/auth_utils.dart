import 'package:flutter_secure_storage/flutter_secure_storage.dart';


class AuthUtils {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<int?> getUserId() async {
    final userIdStr = await _storage.read(key: 'user_id');
    if (userIdStr == null) return null;
    return int.tryParse(userIdStr);
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refresh_token');
  }

  static Future<String?> getUserRole() async {
    return await _storage.read(key: 'user_role');
  }

  static Future<String?> getUsername() async {
    return await _storage.read(key: 'user_userName');
  }

  static Future<void> clearAuthData() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'user_id');
    await _storage.delete(key: 'user_role');
    await _storage.delete(key: 'user_email');
    await _storage.delete(key: 'user_mobileNo');
    await _storage.delete(key: 'user_userName');
    await _storage.delete(key: 'token_expiry');
  }
}
