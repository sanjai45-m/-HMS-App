import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/dashboard_model.dart';
import '../branch/selected_branch_provider.dart'; // Add this import
import '../login/refresh_token_provider.dart';

class DashboardProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  DashboardModel? _dashboardData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DashboardModel? get dashboardData => _dashboardData;

  Future<bool> fetchDashboardDetails({BuildContext? context,  DateTime? dateTime,}) async {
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

      String? branchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        branchId = selectedBranchProvider.selectedBranchId;
      }

      String url = "${BaseUrl.apiUrl}Dashboard/GetDashboardDetails";

      final queryParams = <String>[];

      if (branchId != null && branchId.isNotEmpty) {
        queryParams.add("BranchId=$branchId");
      }

      if (dateTime != null) {
        final formattedDate = "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
        queryParams.add("datetime=$formattedDate");
      }

      if (queryParams.isNotEmpty) {
        url += "?${queryParams.join("&")}";
      }

      print('API URL: $url');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _dashboardData = DashboardModel.fromJson(body);
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch dashboard details.";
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

  Future<DashboardModel?> fetchDashboardDetailsTemp({
    BuildContext? context,
    DateTime? dateTime,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) return null;

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      String? branchId;
      if (context != null) {
        final selectedBranchProvider =
        Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        branchId = selectedBranchProvider.selectedBranchId;
      }

      String url = "${BaseUrl.apiUrl}Dashboard/GetDashboardDetails";

      final queryParams = <String>[];

      if (branchId != null && branchId.isNotEmpty) {
        queryParams.add("BranchId=$branchId");
      }

      if (dateTime != null) {
        final formattedDate =
            "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}";
        queryParams.add("datetime=$formattedDate");
      }

      if (queryParams.isNotEmpty) {
        url += "?${queryParams.join("&")}";
      }
      print('API URL: $url');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return DashboardModel.fromJson(body);
      }

      return null;
    } catch (_) {
      return null;
    }
  }


  void clearData() {
    _dashboardData = null;
    _errorMessage = null;
    notifyListeners();
  }
}
