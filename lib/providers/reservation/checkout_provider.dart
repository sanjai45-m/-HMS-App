import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reservation/checkout_model.dart';
import '../login/refresh_token_provider.dart';

class CheckoutProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  Future<bool> checkoutBooking(
    CheckoutModel checkoutModel,
    int bookingId,
  ) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _error = "Authentication failed";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _error = null;
      _successMessage = null;
      notifyListeners();

      Uri url = Uri.parse(
        "${BaseUrl.apiUrl}Booking/CheckOut?bookingId=$bookingId",
      );

      final requestBody = json.encode(checkoutModel.toJson());
      print("Request Body: $requestBody");

      var response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: requestBody,
      );

      _isLoading = false;
      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = responseData['message'] ?? "Checkout completed successfully!";
        notifyListeners();
        return true;
      } else {
        _error = responseData['message'] ?? "Failed to complete checkout";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = ErrorUtils.extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSuccessMessage() {
    _successMessage = null;
    notifyListeners();
  }
}
