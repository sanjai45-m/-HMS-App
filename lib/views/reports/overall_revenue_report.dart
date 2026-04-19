import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/overall_response_model.dart';
import '../../providers/login/refresh_token_provider.dart';

class RevenueOverviewProvider with ChangeNotifier {
  RevenueOverview? _overview;

  bool _isLoading = false;
  String? _errorMessage;

  String? _fromDate;
  String? _toDate;

  RevenueOverview? get overview => _overview;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setFilters({
    String? fromDate,
    String? toDate,
  }) {
    _fromDate = fromDate;
    _toDate = toDate;
    notifyListeners();
  }

  Future<void> fetchRevenueOverview() async {
    if (_isLoading) return;

    final tokenService = TokenService();
    if (!await tokenService.ensureValidAccessToken()) {
      _errorMessage = "Invalid or expired token";
      notifyListeners();
      return;
    }

    final accessToken =
    await tokenService.storage.read(key: 'access_token');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse("${BaseUrl.apiUrl}Report/GetRevenueOverview"),
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _overview = RevenueOverview.fromJson(body['overview']);
      } else {
        _errorMessage = body['message'] ?? "Request failed";
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _overview = null;
    notifyListeners();
  }
}
