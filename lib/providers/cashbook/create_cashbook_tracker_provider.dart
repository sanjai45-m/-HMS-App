import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/account_payment_tracker/create_payment_tracker_model.dart';
import '../../models/account_payment_tracker/update_payment_tracker_model.dart';
import '../../models/cashbook/create_cashbook_model.dart';
import '../../models/cashbook/update_cashbook_model.dart';
import '../login/refresh_token_provider.dart';

class CreateCashbookTrackerProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createCashbook(CreateCashbookModel payment) async {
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
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}CashBookTransaction/CreateCashBookTransaction",
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(payment.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? "Cash Payment recorded successfully.";
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to Record Cash Payment.";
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

  Future<bool> updateCashbook(UpdateCashbookModel payment) async {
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
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}CashBookTransaction/UpdateCashBookTransaction",
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(payment.toJson()),
      );
      print(payment.toJson());
      final body = json.decode(response.body);

      print(body);
      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? "Cash Payment updated successfully.";
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to Update Cash Payment.";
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

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
