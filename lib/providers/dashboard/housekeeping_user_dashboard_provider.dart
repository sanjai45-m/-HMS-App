import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/housekeeping/housekeeping_user_dashboard_model.dart';
import '../login/refresh_token_provider.dart';

class HousekeepingUserDashboardProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  HouseKeepingRoleDashboard? _housekeepingUserData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  HouseKeepingRoleDashboard? get housekeepingUserData => _housekeepingUserData;

  void resetMessages() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> getAllHousekeepingUserData() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final Uri url = Uri.parse("${BaseUrl.apiUrl}Dashboard/HousekeepingDashboard");
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json', "Authorization": "Bearer $accessToken"},
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final housekeepingUserResponse = HouseKeepingDashboardResponse.fromJson(body);
        _housekeepingUserData = housekeepingUserResponse.details.houseKeepingRoleDashboard;
        return true;
      } else {
        _errorMessage = 'Failed to fetch data. Code: ${response.statusCode}';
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
}
