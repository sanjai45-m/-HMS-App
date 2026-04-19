import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/menusubmenumodel/menu_submenu_list_model.dart';
import '../login/refresh_token_provider.dart';

class MenuSubmenuListProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<AppMenuModel> _menuSubmenuList = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<AppMenuModel> get menuSubmenuList => _menuSubmenuList;

  Future<bool> fetchAllMenuSubmenu() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}UserType/GetAllMenuAndSubMenu");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final values = json.decode(response.body);
      if (response.statusCode == 200) {
        _menuSubmenuList = (values['appMenu'] as List)
            .map((item) => AppMenuModel.fromJson(item))
            .toList();
        return true;
      } else {
        _errorMessage = values['message'] ?? 'Failed to Menu Submenu List';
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
    _menuSubmenuList = [];
    _errorMessage = null;
    notifyListeners();
  }
}
