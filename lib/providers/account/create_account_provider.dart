import 'dart:convert';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/account/create_account_model.dart';
import '../login/refresh_token_provider.dart';
import 'dart:developer' as developer;

class CreateAccountProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String? get successMessage => _successMessage;

  Future<bool> createAccount(CreateAccountModel account) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }
      developer.log('The create driver log is ${account.toJson()}');
      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Accounts/CreateAccount");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(account.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? "Account created successfully.";
        return true;
      } else {
        print(response.statusCode);
        _errorMessage = body['message'] ?? "Failed to create account.";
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

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
