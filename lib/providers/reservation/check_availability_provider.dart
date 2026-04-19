import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reservation/check_availability_model.dart';
import '../login/refresh_token_provider.dart';

class CheckAvailabilityProvider with ChangeNotifier {
  CheckAvailabilityModel? checkavailability;
  String? _error;
  bool _isLoading = false;
  String? _successMessage;
  bool _isAvailable = false;

  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String? get error => _error;
  String? get successMessage => _successMessage;
  bool get isAvailable => _isAvailable;

  Future<bool> checkAvailability(CheckAvailabilityModel enquirymodel) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _error = null;
      notifyListeners();

      Uri url = Uri.parse("${BaseUrl.apiUrl}UpdateRate/CheckAvailability");
      String jsonBody = json.encode(enquirymodel.toJson());

      var response = await http.post(
        url,
        body: jsonBody,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
      );

      _isLoading = false;
      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage =
            responseData['message'] ?? "Availability checked for this room!";
        _isAvailable = responseData['isAvailable'] ?? false;
        notifyListeners();
        return true;
      } else {
        _error =
            json.decode(response.body)['message'] ??
            "Failed to check availability";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = ErrorUtils.extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }
}
