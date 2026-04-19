import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PermissionHelper {
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static Future<Map<String, bool>> getPermission(String menuName) async {
    final accessJson = await _storage.read(key: 'access');
    if (accessJson == null) return {"read": false, "write": false};

    final List<dynamic> accessData = jsonDecode(accessJson);

    final normalized = _normalize(menuName);

    for (var app in accessData) {
      final menuList = app['menuSubmenu'] ?? [];
      for (var menu in menuList) {
        final name = _normalize(menu['menuName']);
        if (name == normalized) {
          return {
            "read": menu['read'] ?? false,
            "write": menu['write'] ?? false,
          };
        }
      }
    }

    return {"read": false, "write": false};
  }

  static Future<bool> canRead(String menuName) async {
    final perms = await getPermission(menuName);
    return perms["read"] == true;
  }

  static Future<bool> canWrite(String menuName) async {
    final perms = await getPermission(menuName);
    return perms["write"] == true;
  }

  static String _normalize(String s) {
    return s.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toLowerCase();
  }
}
