import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';

class LoginProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> login(String UserIdentifier, String password) async {
    final url = Uri.parse("${BaseUrl.apiUrl}Login/Login");
    print('Url: $url');
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final payload = {"UserIdentifier": UserIdentifier, "password": password, "channelId": 2};
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode(payload),
      );

      final values = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = values['message'] ?? "Login successful!";

        final user = values['result'] ?? {};
        final accessToken = values['accessToken'];
        final refreshToken = values['refreshToken'];
        final userId = user['userId'];
        final tokenExpiry = values['tokenExpiry'];
        final fetchedUserName = user['userName'];
        final branchIds = user['branchIds'] ?? [];
        final organizationid = user['organizationId'];
        final role = user['role'] ?? '';
        final access = user['access'] ?? [];
        final resturantIds = user['resturantIds'] ?? [];

        if (accessToken != null) {
          await secureStorage.write(key: 'access_token', value: accessToken);
        }
        if (refreshToken != null) {
          await secureStorage.write(key: 'refresh_token', value: refreshToken);
        }
        if (userId != null) {
          await secureStorage.write(key: 'user_id', value: userId.toString());
        }
        if (tokenExpiry != null) {
          try {
            final expiryTime = DateTime.now().add(Duration(minutes: tokenExpiry));
            await secureStorage.write(key: 'token_expiry', value: expiryTime.toIso8601String());
          } catch (e) {}
        }
        if (fetchedUserName != null) {
          await secureStorage.write(key: 'userName', value: fetchedUserName);
        }

        await secureStorage.write(key: 'role', value: role.toString());
        await secureStorage.write(key: 'branchIds', value: jsonEncode(branchIds));
        if (organizationid != null) {
          await secureStorage.write(key: 'organizationId', value: organizationid.toString());
        }
        await secureStorage.write(key: 'resturantIds', value: jsonEncode(resturantIds));
        await secureStorage.write(key: 'access', value: jsonEncode(access));
        return true;
      } else {
        _errorMessage = values['message'] ?? "Failed to login.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e.toString());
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

  void resetLoading() {
    _isLoading = false;
    notifyListeners();
  }
}

