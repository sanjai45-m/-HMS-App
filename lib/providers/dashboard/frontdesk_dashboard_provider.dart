import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/dashboard_model.dart';
import '../../models/dashboard/frontdesk_dashboard_model.dart';
import '../branch/selected_branch_provider.dart'; // Add this import
import '../login/refresh_token_provider.dart';

class FrontDeskDashboardProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  FrontDeskDashboardModel? _frontDeskDashboardData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  FrontDeskDashboardModel? get frontDeskDashboardData =>
      _frontDeskDashboardData;

  Future<bool> fetchFrontDeskDashboardDetails(DateTime date) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final String url =
          "${BaseUrl.apiUrl}Dashboard/GetFrontOfficeDashboardDetails?dateTime=$date";

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _frontDeskDashboardData =
            FrontDeskDashboardModel.fromJson(body);
        return true;
      } else {
        _errorMessage = body['message'] ??
            "Failed to Fetch FrontDesk Dashboard Details.";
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
    _frontDeskDashboardData = null;
    _errorMessage = null;
    notifyListeners();
  }
}

