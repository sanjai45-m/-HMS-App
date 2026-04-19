// providers/service/create_service_provider.dart

import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/service/create_service_model.dart';
import '../login/refresh_token_provider.dart';

class CreateServiceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createService(CreateServiceModel service) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Service/CreateService");
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      };

      final requestBody = json.encode(service.toJson());

      if (kDebugMode) {
        log('Create Service Request: $requestBody');
      }

      final response = await http.post(
        url,
        headers: headers,
        body: requestBody,
      );

      final body = json.decode(response.body);

      if (kDebugMode) {
        log('Create Service Response: ${response.statusCode} - $body');
      }

      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? "Service created successfully.";
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create service.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      if (kDebugMode) {
        log('Create Service Error: $e');
      }
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
