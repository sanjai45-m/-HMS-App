import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/billdue_dashboard_model.dart';
import '../login/refresh_token_provider.dart';

class BillDueProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  BillDueResponse? _billDueDashboardData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  BillDueResponse? get billDueDashboardData => _billDueDashboardData;

  Future<bool> fetchBillDueProvider(
    DateTime startDate,
    DateTime endDate,
    int branchId,
  ) async {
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

      final String url =
          "${BaseUrl.apiUrl}Dashboard/GetBillDueDetails?startDate=$startDate&endDate=$endDate&BranchId=$branchId";

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _billDueDashboardData = BillDueResponse.fromJson(body);
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to Fetch Bill Due Details.";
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
    _billDueDashboardData = null;
    _errorMessage = null;
    notifyListeners();
  }
}
