import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/expense/expense_amount_by_date_model.dart';
import '../login/refresh_token_provider.dart';

class ExpenseAmountByDateProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<ExpenseAmountByDate> _items = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ExpenseAmountByDate> get items => _items;

  Future<bool> fetchExpenseAmountByDate({
    DateTime? fromDate,
    DateTime? toDate,
    List<int>? expenseCategoryIds,
    bool getPending = false,
    bool getPaid = false,
    bool getPartial = false,
  }) async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}Expense/GetExpenseAmountByDate");

      final request = ExpenseAmountRequestFilter(
        fromDate: fromDate,
        toDate: toDate,
        expenseCategoryIds: expenseCategoryIds,
        getPending: getPending,
        getPaid: getPaid,
        getPartial: getPartial,
      );

      print("expense amount by date request ${request.toJson()}");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final parsed = ExpenseAmountByDateResponse.fromJson(body);
        _items = parsed.items;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch expense amounts";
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
    _items = [];
    _errorMessage = null;
    notifyListeners();
  }
}
