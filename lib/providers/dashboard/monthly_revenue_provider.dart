import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/dashboard/monthly_revenue_model.dart';
import '../login/refresh_token_provider.dart';

class GetMonthlyRevenueProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<MonthlyRevenueModel> _monthlyRevenue = [];
  int? _selectedYear;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<MonthlyRevenueModel> get monthlyRevenue => _monthlyRevenue;
  int? get selectedYear => _selectedYear;

  /// Fetch monthly revenue for a specific year
  Future<bool> fetchMonthlyRevenue(int year) async {
    print("Step 1: Starting fetchMonthlyRevenue for year $year");
    try {
      print("Step 2: Creating TokenService instance.");
      final tokenService = TokenService();
      print("Step 3: Ensuring access token is valid.");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        print("Step 4: Token is not valid. Error: $_errorMessage");
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _selectedYear = year;
      print("Step 4: State updated to loading for year $year.");
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Dashboard/GetMonthlyRevenue?year=$year",
      );

      print("Step 5: Making POST request to $url");
      final Map<String, dynamic> requestBody = {'year': year};

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );

      print("Step 6: Decoding response body.");
      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        print("Step 7: Response successful (status code 200).");
        final List<dynamic>? revenueListRaw =
            (body is Map<String, dynamic> && body['data'] != null)
            ? body['data'] as List<dynamic>
            : null;

        if (revenueListRaw != null) {
          print("Step 8: Parsing monthly revenue data.");
          _monthlyRevenue = revenueListRaw
              .map(
                (e) => MonthlyRevenueModel.fromJson(e as Map<String, dynamic>),
              )
              .toList();
          print(
            "Step 9: Monthly revenue data parsed successfully. Found ${revenueListRaw.length} items.",
          );
        } else {
          print(
            "Step 8: No 'data' found in the response body. Setting monthly revenue to empty list.",
          );
          _monthlyRevenue = [];
        }
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch monthly revenue.";
        return false;
      }
    } catch (e) {
      print("Step ERROR: An exception occurred: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      print(
        "Step FINAL: fetchMonthlyRevenue finished. isLoading set to false.",
      );
      notifyListeners();
    }
  }

  /// Clear all data
  void clearData() {
    _monthlyRevenue = [];
    _errorMessage = null;
    _selectedYear = null;
    notifyListeners();
  }

  /// Get revenue for a specific month
  double? getRevenueForMonth(int month) {
    try {
      final revenueData = _monthlyRevenue.firstWhere(
        (data) => data.month == month,
        orElse: () => MonthlyRevenueModel(month: month, revenue: 0.0),
      );
      return revenueData.revenue;
    } catch (e) {
      return 0.0;
    }
  }

  /// Get total revenue for the selected year
  double get totalRevenue {
    return _monthlyRevenue.fold(0.0, (sum, item) => sum + item.revenue);
  }

  /// Check if data exists for a specific year
  bool hasDataForYear(int year) {
    return _selectedYear == year && _monthlyRevenue.isNotEmpty;
  }

  /// Returns a list of years from 2023 to the current local year.
  List<int> get yearOptions {
    final currentYear = DateTime.now().year;
    // Generates a list of years from 2023 up to and including the current year.
    return List<int>.generate(currentYear - 2023 + 1, (i) => 2023 + i);
  }
}
