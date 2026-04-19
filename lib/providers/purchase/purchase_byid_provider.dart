import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/purchase/purchase_byid_model.dart';
import '../login/refresh_token_provider.dart';

class PurchaseByIdProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  PurchaseItem? _purchase;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PurchaseItem? get purchase => _purchase;

  Future<bool> fetchPurchaseById(int id) async {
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

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Purchase/GetPurchaseById?id=$id",
      );

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final purchaseResponse = PurchaseListByIdResponse.fromJson(body);
        final purchase = purchaseResponse.purchases;
        _purchase = purchase.isNotEmpty ? purchase.first : null;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch purchase.";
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
    _purchase = null;
    _errorMessage = null;
    notifyListeners();
  }
}

