import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundary_product/laundry_service_model.dart';
import '../login/refresh_token_provider.dart';

class LaundryServiceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<LaundryServiceData> _laundryServices = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<LaundryServiceData> get laundryServices => _laundryServices;

  Future<bool> fetchLaundryServices() async {
    try {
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

      final response = await http.get(
        Uri.parse("${BaseUrl.apiUrl}Laundry/GetLaundryServices"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final laundryServiceModel = LaundryServiceModel.fromJson(body);
        _laundryServices = laundryServiceModel.data ?? [];
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch laundry services.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _laundryServices = [];
    _errorMessage = null;
    notifyListeners();
  }

  // Helper method to get service names only
  List<String> getServiceNames() {
    return _laundryServices
        .where((service) => service.status == 1)
        .map((service) => service.laundryServiceName ?? '')
        .where((name) => name.isNotEmpty)
        .toList();
  }

  // Helper method to get service by name
  LaundryServiceData? getServiceByName(String serviceName) {
    return _laundryServices.firstWhere(
          (service) => service.laundryServiceName == serviceName,
      orElse: () => LaundryServiceData(),
    );
  }
}