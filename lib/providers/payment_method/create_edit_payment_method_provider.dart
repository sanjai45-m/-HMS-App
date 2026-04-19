// providers/payment_method/create_edit_payment_method_provider.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/payment_method/payment_method_model.dart';
import '../login/refresh_token_provider.dart';

class CreateEditPaymentMethodProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<bool> createPaymentMethod({
    required String name,
    required String code,
  }) async {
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

    try {
      final request = CreatePaymentMethodRequest(name: name, code: code);

      final url = Uri.parse(
        "${BaseUrl.apiUrl}PaymentMethods/CreatePaymentMethod",
      );

      print('Creating payment method at: $url');
      print('Request body: ${json.encode(request.toJson())}');

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage =
            responseBody['message'] ?? "Payment Method Created Successfully";
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            responseBody['message'] ?? "Failed to create payment method.";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('Error creating payment method: $e');
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePaymentMethod({
    required int paymentMethodId,
    required String name,
    required bool isActive,
  }) async {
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

    try {
      final requestBody = {
        'paymentMethodId': paymentMethodId,
        'name': name,
        'isActive': isActive,
      };

      final url = Uri.parse(
        "${BaseUrl.apiUrl}PaymentMethods/UpdatePaymentMethods",
      );

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(requestBody),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage =
            responseBody['message'] ?? "Payment Method Updated Successfully";
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            responseBody['message'] ?? "Failed to update payment method.";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('Error updating payment method: $e');
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
