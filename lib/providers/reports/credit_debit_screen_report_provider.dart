import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/credit_debit_screen_request_model.dart';
import '../../models/reports_model/credit_debit_screen_response_model.dart';
import '../login/refresh_token_provider.dart';

class CreditDebitScreenReportProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<TransactionItem> _services = [];
  double _totalCredit = 0.0;
  double _totalDebit = 0.0;
  double _balance = 0.0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<TransactionItem> get services => _services;
  double get totalCredit => _totalCredit;
  double get totalDebit => _totalDebit;
  double get balance => _balance;

  void resetMessages() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> getAllCreditDebit(CreditDebitScreenRequestModel request) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final url = Uri.parse("${BaseUrl.apiUrl}Report/CreditDebit");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: jsonEncode(request.toJson()),
      );
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final summary = TransactionSummary.fromJson(body);

        _services = summary.transactions;
        _totalCredit = summary.totalCredit;
        _totalDebit = summary.totalDebit;
        _balance = summary.balance;
        return true;
      } else {
        _errorMessage =
            'Failed to fetch services. Status code: ${response.statusCode}';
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
}
