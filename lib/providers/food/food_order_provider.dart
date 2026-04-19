// providers/food/order_provider.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/utils/constant.dart';
import '../../models/food/food_order_model.dart';
import '../login/refresh_token_provider.dart';

class OrderProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  FoodOrderResponse? _orderResponse;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  FoodOrderResponse? get orderResponse => _orderResponse;

  Future<bool> placeOrder(FoodOrderRequest orderRequest) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final response = await http.post(
        Uri.parse('${BaseUrl.apiUrl}FoodOrder/PlaceOrder'),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(orderRequest.toJson()),
      );

      _isLoading = false;
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        _orderResponse = FoodOrderResponse.fromJson(responseData);
        notifyListeners();
        return true;
      } else {
        final errorData = json.decode(response.body);
        _errorMessage = errorData['message'] ?? 'Failed to place order. Status: ${response.statusCode}';
        notifyListeners();
        return false;
      }
    } catch (error) {
      _isLoading = false;
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  void clearOrder() {
    _orderResponse = null;
    _errorMessage = null;
    notifyListeners();
  }
}
