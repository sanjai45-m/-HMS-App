import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/driver_login/create_driver_login_model.dart';
import '../login/refresh_token_provider.dart';

class CreateDriverLoginProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;

  Future<bool> createDriverLog({
    required DateTime driverLogDate,
    required String vehicleNumber,
    required DateTime returnedTime,
    required DateTime parkedTime,
    required List<DriverLogDescription> driverLogDescriptions,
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

      _isLoading = true;
      _errorMessage = null;
      _isSuccess = false;
      notifyListeners();

      final driverLogData = CreateDriverLog(
        driverLogDate: driverLogDate,
        vehicleNumber: vehicleNumber,
        returnedTime: returnedTime,
        parkedTime: parkedTime,
        driverLogDescriptions: driverLogDescriptions,
      );

      log('Creating driver log payload: ${driverLogData.toJson()}');

      final url = Uri.parse("${BaseUrl.apiUrl}DriverLogin/CreateDriverLog");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(driverLogData.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        _errorMessage = null;
        return true;
      } else {
        print(response.statusCode);
        _errorMessage = body['message'] ?? "Failed to create driver log.";
        _isSuccess = false;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isSuccess = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }



  void clearState() {
    _isLoading = false;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();
  }
}