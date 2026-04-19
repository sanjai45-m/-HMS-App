import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/owner_dashboard_reservation_consolidation_model.dart';
import '../login/refresh_token_provider.dart';

class OwnerDashboardReservationConsolidationProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  OwnerDashboardModel? _ownerDashboardData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  OwnerDashboardModel? get ownerDashboardData => _ownerDashboardData;

  Future<bool> fetchOwnerDashboardConsolidation(DateTime date) async {
    print(
      '[PROVIDER] fetchOwnerDashboardConsolidation called with date=$date now=${DateTime.now().toIso8601String()}',
    );
    _isLoading = true;
    _ownerDashboardData = null;
    notifyListeners();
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
          "${BaseUrl.apiUrl}Dashboard/GetReservationConsolidation?dateTime=$date";
      print(
        '[PROVIDER] calling url=$url now=${DateTime.now().toIso8601String()}',
      );

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );
      print(
        '[PROVIDER] response status=${response.statusCode} body=${response.body} now=${DateTime.now().toIso8601String()}',
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        print("consolidation value" + response.body);
        _ownerDashboardData = OwnerDashboardModel.fromJson(body);
        return true;
      } else {
        _errorMessage =
            body['message'] ??
            "Failed to Fetch Owner Dashboard Reservation Consolidation Details.";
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
    _ownerDashboardData = null;
    _errorMessage = null;
    notifyListeners();
  }
}
