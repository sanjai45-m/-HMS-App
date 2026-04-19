import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/login/forgot_password_model.dart';
import '../../models/login/verify_otp_model.dart';

class ForgotPasswordProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isVerifyingOtp = false;
  String? _errorMessage;
  String? _successMessage;
  VerifyOtpResponse? _verifyOtpResponse;

  bool get isLoading => _isLoading;
  bool get isVerifyingOtp => _isVerifyingOtp;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  VerifyOtpResponse? get verifyOtpResponse => _verifyOtpResponse;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<bool> sendOtp({required String phoneOrEmail}) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Login/ForgotPassword?PhoneOrEmail=$phoneOrEmail",
      );

      print('Sending OTP request to: $url');
      print('Phone/Email: $phoneOrEmail');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final forgotPasswordResponse = ForgotPasswordResponse.fromJson(body);
        _successMessage = forgotPasswordResponse.message;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            body['message'] ??
            body['Message'] ??
            body['error'] ??
            'Failed to send OTP. Status: ${response.statusCode}';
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

  Future<bool> verifyOtp({
    required String phoneOrEmail,
    required String code,
  }) async {
    try {
      _isVerifyingOtp = true;
      _errorMessage = null;
      _successMessage = null;
      _verifyOtpResponse = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Login/ResetPassword-verify-otp");

      print('Verifying OTP request to: $url');
      print('Phone/Email: $phoneOrEmail');
      print('Code: $code');

      final verifyOtpRequest = VerifyOtpRequest(
        phoneOrEmail: phoneOrEmail,
        code: code,
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(verifyOtpRequest.toJson()),
      );

      print('OTP Verification Response status: ${response.statusCode}');
      print('OTP Verification Response body: ${response.body}');

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _verifyOtpResponse = VerifyOtpResponse.fromJson(body);
        _successMessage = _verifyOtpResponse!.message;
        _errorMessage = null;
        if (_verifyOtpResponse?.accessToken != null &&
            _verifyOtpResponse!.accessToken!.isNotEmpty) {
          await _storage.write(
            key: 'accessTokenPassword',
            value: _verifyOtpResponse!.accessToken!,
          );
          print('Access token stored for password reset');
        } else {
          print('No access token received in response');
        }
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            body['message'] ??
            body['Message'] ??
            body['error'] ??
            'Invalid OTP. Please try again. Status: ${response.statusCode}';
        _successMessage = null;
        _verifyOtpResponse = null;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      _verifyOtpResponse = null;
      notifyListeners();
      return false;
    } finally {
      _isVerifyingOtp = false;
      notifyListeners();
    }
  }

  Future<bool> resendOtp({required String phoneOrEmail}) async {
    return await sendOtp(phoneOrEmail: phoneOrEmail);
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

  void clearVerifyOtpResponse() {
    _verifyOtpResponse = null;
    notifyListeners();
  }
}
