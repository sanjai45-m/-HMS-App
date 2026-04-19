import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/account_dashboard_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class AccountDashboardProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  AccountDashboardModel? _accountDashboardData;
  Map<String, AccountDashboardModel> _accountCache = {};

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  AccountDashboardModel? get accountDashboardData => _accountDashboardData;

  Future<bool> fetchAccountDashboardDetails({
    required int accountId,
    required DateTime fromDate,
    required DateTime toDate,
    BuildContext? context,
    bool forceRefresh = false,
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

      final fromStr = fromDate.toIso8601String().split('T')[0];
      final toStr = toDate.toIso8601String().split('T')[0];
      final cacheKey = '${accountId}_${fromStr}_$toStr';

      if (_accountCache.containsKey(cacheKey) && !forceRefresh) {
        _accountDashboardData = _accountCache[cacheKey];
        _errorMessage = null;
        notifyListeners();
        return true;
      }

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

      String url = "${BaseUrl.apiUrl}Dashboard/AccountDashboardDetails";

      final params = {
        'accountId': accountId.toString(),
        'fromDate': fromStr,
        'toDate': toStr,
      };

      if (branchId != null && branchId.isNotEmpty) {
        params['BranchId'] = branchId;
      }

      final queryString = Uri(queryParameters: params).query;
      url = '$url?$queryString';

      print('Fetching account dashboard from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        _accountDashboardData = AccountDashboardModel.fromJson(body);

        _accountCache[cacheKey] = _accountDashboardData!;

        return true;
      } else if (response.statusCode == 404) {
        _errorMessage = "No data found for selected account and date.";
        return false;
      } else {
        final body = json.decode(response.body);
        _errorMessage = body['message'] ?? "Failed to fetch account details.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print('Error fetching account dashboard: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<int, AccountDashboardModel>> fetchMultipleAccountDetails({
    required List<int> accountIds,
    required DateTime fromDate,
    required DateTime toDate,
    BuildContext? context,
  }) async {
    final results = <int, AccountDashboardModel>{};

    for (final accountId in accountIds) {
      final success = await fetchAccountDashboardDetails(
        accountId: accountId,
        fromDate: fromDate,
        toDate: toDate,
        context: context,
      );

      if (success && _accountDashboardData != null) {
        results[accountId] = _accountDashboardData!;
      }
    }

    return results;
  }

  void clearData() {
    _accountDashboardData = null;
    _errorMessage = null;
    _accountCache.clear();
    notifyListeners();
  }

  void clearCacheForDate(DateTime date) {
    final datePrefix = date.toIso8601String().split('T')[0];
    _accountCache.removeWhere((key, value) => key.contains(datePrefix));
  }
}
