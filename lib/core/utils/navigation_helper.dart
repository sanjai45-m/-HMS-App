import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../views/dashboard/admin_dashboard/admin_dashboard_screen.dart';
import '../../views/dashboard/dashboard_screen.dart';
import '../../views/dashboard/frontoffice_dashboard_screen.dart';
import '../../views/dashboard/role_dashboard/housekeeping_dashboard.dart';
import '../../views/dashboard/role_dashboard/restaurant_dashboard_screen.dart';
import '../../views/driver_log_in/driver_log_in_management.dart';
import 'helpers.dart';

class NavigationHelpers {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<Widget> getDashboardByRole() async {
    final roleRaw = await _storage.read(key: 'role') ?? '';
    final role = roleRaw.replaceAll(" ", "").toLowerCase();

    switch (role) {
      case 'housekeeping':
        return HousekeepingDashboardScreen();
      case 'frontoffice':
        return const FrontOfficeDashboardScreen();
      case 'restaurant':
        return const RestaurantDashboardScreen();
      case 'superadmin':
        return const DashboardScreen();
      case 'admin':
        return const AdminDashboardScreen();
      case 'driver':
        return const DriverLoginScreen();
      default:
        return const DashboardScreen();
    }
  }

  static Future<void> navigateToDashboardByRole(
    BuildContext context, {
    bool replace = false,
    int ms = 100,
  }) async {
    final destination = await getDashboardByRole();

    if (replace) {
      pushReplacementFast(context, destination, ms: ms);
    } else {
      pushFast(context, destination, ms: ms);
    }
  }
}
