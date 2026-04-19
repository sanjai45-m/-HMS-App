import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/revenue_expense_summary_model.dart';
import '../login/refresh_token_provider.dart';

class RevenueExpenseSummaryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  RevenueExpenseSummaryModel? _summary;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RevenueExpenseSummaryModel? get summary => _summary;

  Future<bool> getRevenueExpenseSummary({
    required int branchId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please login again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // if (isForToday) {
      //   startDate = "";
      //   endDate = "";
      // }

      String urlString =
          "${BaseUrl.apiUrl}Dashboard/GetRevenue&ExpenseSummary?BranchId=$branchId";

      if (startDate != null && startDate.isNotEmpty) {
        urlString += "&fromDate=$startDate";
      }
      if (endDate != null && endDate.isNotEmpty) {
        urlString += "&toDate=$endDate";
      }

      final url = Uri.parse(urlString);

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        _summary = RevenueExpenseSummaryModel.fromJson(body);
        notifyListeners();
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ?? "Failed to fetch revenue & expense summary.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetMessages() {
    _errorMessage = null;
    notifyListeners();
  }
}
