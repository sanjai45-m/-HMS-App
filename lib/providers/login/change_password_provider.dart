import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/login/change_password_model.dart';

class ChangePasswordProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> changePassword({
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      // Get the stored access token for password reset
      final accessToken = await _storage.read(key: 'accessTokenPassword');

      if (accessToken == null || accessToken.isEmpty) {
        _errorMessage = 'Session expired. Please restart password reset process.';
        _successMessage = null;
        notifyListeners();
        return false;
      }

      final url = Uri.parse("${BaseUrl.apiUrl}Login/ChangePassword");

      print('Change Password request to: $url');
      print('Access Token: ${accessToken.substring(0, 20)}...');
      print('New Password: $newPassword');
      print('Confirm Password: $confirmPassword');

      final changePasswordRequest = ChangePasswordRequest(
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: json.encode(changePasswordRequest.toJson()),
      );

      print('Change Password Response status: ${response.statusCode}');
      print('Change Password Response body: ${response.body}');

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final changePasswordResponse = ChangePasswordResponse.fromJson(body);
        _successMessage = changePasswordResponse.message;
        _errorMessage = null;

        // Clear the password reset token after successful password change
        await _storage.delete(key: 'accessTokenPassword');
        print('Password reset token cleared after successful password change');

        notifyListeners();
        return true;
      } else {
        _errorMessage =
            body['message'] ??
                body['Message'] ??
                body['error'] ??
                'Failed to change password. Status: ${response.statusCode}';
        _successMessage = null;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> hasPasswordResetToken() async {
    final token = await _storage.read(key: 'accessTokenPassword');
    return token != null && token.isNotEmpty;
  }

  Future<String?> getStoredToken() async {
    return await _storage.read(key: 'accessTokenPassword');
  }

  Future<void> clearPasswordResetToken() async {
    await _storage.delete(key: 'accessTokenPassword');
    notifyListeners();
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}