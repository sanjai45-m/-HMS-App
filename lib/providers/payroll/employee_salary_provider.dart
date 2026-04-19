import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/payroll/employee_salary_model.dart';
import '../login/refresh_token_provider.dart';

class EmployeeSalaryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  EmployeeSalaryDetailResponse? _employeeSalaryData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  EmployeeSalaryDetailResponse? get employeeSalaryData => _employeeSalaryData;

  /// Fetch employee salary details
  Future<bool> fetchEmployeeSalaryDetail({
    required int employeeId,
    required int month,
    required int year,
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

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Salary/GetEmployeeSalaryDetail?employeeId=$employeeId&month=$month&year=$year",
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
        _employeeSalaryData = EmployeeSalaryDetailResponse.fromJson(body);
        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to fetch employee salary data.";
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
    _employeeSalaryData = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }
}
