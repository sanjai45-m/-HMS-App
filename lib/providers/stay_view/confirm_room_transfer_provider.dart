import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/stay_view/confirm_room_transfer_request_model.dart';
import '../login/refresh_token_provider.dart';

class ConfirmRoomTransferProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> confirmRoomTransfer(RoomTransferRequestModel request) async {
    try {
      print('THe request payload is ${request.toJson()}');
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) return false;

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;

      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Booking/ExchangeAndExtendRoom");

      debugPrint("API Request URL: $url");
      final requestBody = json.encode(request.toJson());
      debugPrint("API Request Body: $requestBody");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: requestBody,
      );

      debugPrint("API Response Status Code: ${response.statusCode}");
      debugPrint("API Response Body: ${response.body}");
      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? "Room Transferred Successfully.";
        notifyListeners();
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to Extend Room ";
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("API Error: $e");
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
