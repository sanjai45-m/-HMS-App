import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/payroll/payroll_model.dart';
import '../login/refresh_token_provider.dart';

class PayrollProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  PayrollSummaryResponse? _payrollData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PayrollSummaryResponse? get payrollData => _payrollData;

  List<EmployeePayroll> get employees {
    return _payrollData?.employees ?? [];
  }

  double get totalPendingAmount {
    return _payrollData?.totalPendingAmount ?? 0.0;
  }

  double get totalCurrentMonthPayable {
    return _payrollData?.totalCurrentMonthPayable ?? 0.0;
  }

  /// Fetch payroll summary data
  Future<bool> fetchPayrollSummary() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}Salary/summary");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _payrollData = PayrollSummaryResponse.fromJson(body);
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch payroll data.";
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
    _payrollData = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }
}
