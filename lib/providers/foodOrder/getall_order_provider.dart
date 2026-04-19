import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/foodOrder/getall_orders_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllOrdersProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  GetAllOrdersModel? _orders;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  GetAllOrdersModel? get orders => _orders;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess(String? msg) {
    _successMessage = msg;
    notifyListeners();
  }

  Future<bool> fetchAllOrders({
    int? branchId,
    int? restaurantId,
    int? orderStatusId,
  }) async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        _setLoading(false);
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final uri = Uri.parse("${BaseUrl.apiUrl}FoodOrder/GetAllOrders");

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body is Map<String, dynamic>) {
          _orders = GetAllOrdersModel.fromJson(body);
        } else {
          _orders = GetAllOrdersModel(orderList: []);
        }
        _setSuccess('Orders fetched successfully.');
        return true;
      } else {
        _setError(
          body is Map
              ? (body['message'] ?? ErrorUtils.extractErrorMessage(body))
              : ErrorUtils.extractErrorMessage(response),
        );
        return false;
      }
    } catch (e) {
      _setError(ErrorUtils.extractErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Clear cached orders & messages
  void clear() {
    _orders = null;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Reset only messages (keeps cached orders)
  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
