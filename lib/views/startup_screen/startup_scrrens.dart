import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/helpers.dart';
import '../dashboard/admin_dashboard/admin_dashboard_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../dashboard/frontoffice_dashboard_screen.dart';
import '../dashboard/role_dashboard/housekeeping_dashboard.dart';
import '../dashboard/role_dashboard/restaurant_dashboard_screen.dart';
import '../driver_log_in/driver_log_in_management.dart';
import '../login/login_screen.dart';
import '../onboardingscreen/onboarding_screen.dart';

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateBasedOnState();
    });
  }

  Future<Widget> _getScreenByRole() async {
    final storage = const FlutterSecureStorage();
    final roleRaw = await storage.read(key: 'role') ?? '';
    final role = roleRaw.replaceAll(" ", "").toLowerCase();

    debugPrint('Splash -> Startup navigation userrole:$roleRaw');
    debugPrint('Splash -> Startup navigation userrole:$role');
    if (role.contains('driver')) {
      debugPrint('Startup: Navigating to DriverLoginScreen');
      return const DriverLoginScreen();
    } else if (role.contains('housekeeping')) {
      return HousekeepingDashboardScreen();
    } else if (role.contains('frontoffice')) {
      return const FrontOfficeDashboardScreen(); //  FrontOfficeDashboardScreen
    } else if (role.contains('restaurant')) {
      return const RestaurantDashboardScreen();
    } else if (role.contains('superadmin')) {
      return const DashboardScreen();
    } else if (role.contains('admin')) {
      return const AdminDashboardScreen();
    }

    return const DashboardScreen(); // fallback
  }

  Future<void> _navigateBasedOnState() async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));
      final prefs = await SharedPreferences.getInstance();
      final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

      if (!mounted) return;

      // Step 1: Onboarding
      if (!hasSeenOnboarding) {
        await pushReplacementFast(context, const OnboardingScreen(), ms: 100);
        return;
      }

      // Step 2: Logged in?
      final userId = await secureStorage.read(key: 'user_id');
      if (!mounted) return;

      if (userId != null) {
        // Step 3: Role-Based Navigation
        final destination = await _getScreenByRole();
        if (!mounted) return;

        await pushAndRemoveUntilFast(
          context,
          destination,
          (route) => false,
          ms: 100,
        );
        return;
      }

      // Step 4: Not logged in → Login Screen
      await pushReplacementFast(context, const LoginScreen(), ms: 100);
    } catch (e, st) {
      debugPrint('Startup navigation error: $e\n$st');
      if (!mounted) return;
      await pushReplacementFast(context, const LoginScreen(), ms: 100);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
