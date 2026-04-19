// providers/addon/addon_provider.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../models/addon/addon_model.dart';
import '../login/refresh_token_provider.dart';

class AddonProvider with ChangeNotifier {
  List<AddonModel> _addons = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AddonModel> get addons => _addons;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> fetchAllActiveAddons({
    String baseUrl = BaseUrl.apiUrl,
    int? branchId, // Optional filter by branch
  }) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();

    if (!isTokenValid) {
      _errorMessage = 'Session expired. Please log in again.';
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String url = '${baseUrl}AddOn/GetAllAddon';

      // Add branch filter if provided
      if (branchId != null) {
        url += '?branchId=$branchId';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
      );

      _isLoading = false;

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          _errorMessage = 'Empty response from server';
          notifyListeners();
          return false;
        }

        try {
          final Map<String, dynamic> responseData = json.decode(response.body);
          final List<dynamic> addonsList = responseData['addOn'] ?? [];

          _addons = addonsList.map((addonJson) {
            return AddonModel.fromJson(addonJson as Map<String, dynamic>);
          }).toList();

          print('✅ Successfully loaded ${_addons.length} addons');
          notifyListeners();
          return true;
        } catch (parseError) {
          _errorMessage = 'Failed to parse addon data: $parseError';
          print('❌ JSON parsing error: $parseError');
          print('❌ Response body: ${response.body}');
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage =
            'Failed to load addons: ${response.statusCode} - ${response.reasonPhrase}';
        print('❌ HTTP Error: $_errorMessage');
        print('❌ Response body: ${response.body}');
        notifyListeners();
        return false;
      }
    } catch (error) {
      _isLoading = false;
      _errorMessage = 'Network error: $error';
      print('❌ Network error: $error');
      notifyListeners();
      return false;
    }
  }

  // Filter addons by branch
  List<AddonModel> getAddonsByBranch(int branchId) {
    return _addons.where((addon) => addon.branchId == branchId).toList();
  }

  // Get addons available for specific room type
  List<AddonModel> getAddonsForRoomType(String roomTypeName, {int? branchId}) {
    List<AddonModel> filteredAddons;

    if (branchId != null) {
      filteredAddons = getAddonsByBranch(branchId);
    } else {
      filteredAddons = List.from(_addons);
    }

    return filteredAddons
        .where((addon) => addon.isAvailableForRoomType(roomTypeName))
        .toList();
  }

  // Get addon by ID
  AddonModel? getAddonById(int addonId) {
    try {
      return _addons.firstWhere((addon) => addon.addOnId == addonId);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
