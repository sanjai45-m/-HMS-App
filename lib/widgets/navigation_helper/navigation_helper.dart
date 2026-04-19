import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/views/menu/allcontrols_master_page.dart';

class NavigationHelper {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static const List<String> _masterControlKeys = [
    "usermanagement",
    "rolemanagement",
    "organization",
    "branch",
    "employeetype",
    "department",
    "amenities",
    "roomtype",
    "rooms",
    "servicecategory",
    "services",
    "addons",
    "packagecategory",
    "packages",
    "taxes",
    "expensescategory",
    "laundryproduct",
    "laundryrequest",
    "restaurant",
    "foodcategory",
    "foodbeverages",
    "webconfig",
    "agent",
    "vendor",
    "dailyissueslog",
  ];

  /// Navigate to Master Control page with user's accessible items
  static Future<void> navigateToMasterControl(BuildContext context) async {
    final accessJson = await _secureStorage.read(key: 'access');

    if (accessJson != null) {
      final List<dynamic> accessData = jsonDecode(accessJson);
      final List<Map<String, dynamic>> masterItems = [];

      for (var app in accessData) {
        final menuList = app['menuSubmenu'] ?? [];
        for (var menu in menuList) {
          final menuName = (menu['menuName'] ?? '')
              .toString()
              .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
              .toLowerCase();

          if (_masterControlKeys.contains(menuName) && menu['read'] == true) {
            masterItems.add(menu);
          }
        }
      }
      masterItems.sort((a, b) {
        final nameA = (a['menuName'] ?? '').toString().toLowerCase();
        final nameB = (b['menuName'] ?? '').toString().toLowerCase();
        return nameA.compareTo(nameB);
      });
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                AllControlsMasterPage(masterItems: masterItems),
          ),
        );
      }
    } else {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  /// Get master control items without navigation
  static Future<List<Map<String, dynamic>>> getMasterControlItems() async {
    final accessJson = await _secureStorage.read(key: 'access');

    if (accessJson == null) return [];

    final List<dynamic> accessData = jsonDecode(accessJson);
    final List<Map<String, dynamic>> masterItems = [];

    for (var app in accessData) {
      final menuList = app['menuSubmenu'] ?? [];
      for (var menu in menuList) {
        final menuName = (menu['menuName'] ?? '')
            .toString()
            .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
            .toLowerCase();

        if (_masterControlKeys.contains(menuName) && menu['read'] == true) {
          masterItems.add(menu);
        }
      }
    }

    return masterItems;
  }
}
