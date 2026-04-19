import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/guest/update_guest_model.dart';
import '../login/refresh_token_provider.dart';

class GuestDetailUpdateProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  GuestDetailUpdateModel? _guestDetail;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  GuestDetailUpdateModel? get guestDetail => _guestDetail;

  Future<bool> fetchGuestDetails(int guestDetailId) async {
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
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Booking/GetGuestDetails?GuestDetailId=$guestDetailId",);
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        _guestDetail = GuestDetailUpdateModel.fromJson(body);
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            "Failed to fetch guest details. Status: ${response.statusCode}";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateGuestDetail({
    required GuestDetailUpdateModel model,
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
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Booking/EditCustomerDetails",);

      final requestBody = model.toJson();

      log("Request body: $requestBody");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );



      dynamic body;
      try {
        body = response.body.isNotEmpty ? json.decode(response.body) : null;
      } catch (e) {
        print("Error decoding response: $e");
        body = null;
      }

      if (response.statusCode == 200) {
        _successMessage = (body is Map && body['message'] != null)
            ? body['message'] as String
            : "Guest details updated successfully.";

        _guestDetail = model;
        notifyListeners();
        return true;
      } else {
        _errorMessage = (body is Map && body['message'] != null)
            ? body['message'] as String
            : "Failed to update guest details. Status: ${response.statusCode}";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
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
