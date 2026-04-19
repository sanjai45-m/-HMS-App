// stay_view_provider.dart
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/stay_view/get_user_by_role_access_model.dart';
import '../../models/stay_view/stay_view_model.dart';
import '../login/refresh_token_provider.dart';

class GetUserByRoleAccess with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<GetUserByRoleAccessModel> _userByRoleAccessData = [];
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<GetUserByRoleAccessModel> get userByRoleAccessData => _userByRoleAccessData;

  Future<bool> fetchUserByRoleAccess(int menuId, bool canRead, bool canWrite) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _safeNotify();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _safeNotify();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}User/GetUserByRoleAccess?menuId=$menuId&canRead=$canRead&canWrite=$canWrite",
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
        if (body["users"] != null) {
          _userByRoleAccessData = (body["users"] as List)
              .map((user) => GetUserByRoleAccessModel.fromJson(user))
              .toList();
        } else {
          _userByRoleAccessData = [];
        }
        return true;
      } else {
        _errorMessage = body["message"] ?? "Failed to fetch user access data.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  void clearData() {
    _userByRoleAccessData = [];
    _errorMessage = null;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

