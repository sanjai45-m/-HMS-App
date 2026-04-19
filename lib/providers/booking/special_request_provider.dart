import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../login/refresh_token_provider.dart';

class SpecialRequestProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> addSpecialRequest({
    required int bookingId,
    required String specialRequest,
    required BuildContext context,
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

      final url = Uri.parse("${BaseUrl.apiUrl}Booking/AddSpecialRequest");

      final requestBody = json.encode({
        "specialRequest": specialRequest,
        "bookingId": bookingId,
      });

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        _successMessage =
            body['message'] ?? "Special request added successfully";
        notifyListeners();

        Future.delayed(const Duration(seconds: 3), () {
          _successMessage = null;
          notifyListeners();
        });

        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to add special request. Status: ${response.statusCode}";
        notifyListeners();

        Future.delayed(const Duration(seconds: 3), () {
          _errorMessage = null;
          notifyListeners();
        });

        return false;
      }
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();

      Future.delayed(const Duration(seconds: 3), () {
        _errorMessage = null;
        notifyListeners();
      });

      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> allocateRoom({
    required int bookRoomMapId,
    required String roomNumber,
    required BuildContext context,
  }) async {
    try {
      print('--- [API CALL START: allocateRoom] ---');
      print(
        'Payload Details -> bookRoomMapId: $bookRoomMapId, roomNumber: "$roomNumber"',
      );

      final tokenService = TokenService();
      print('Action: Checking token validity...');
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        print('Error: Token is invalid or expired.');
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      print(
        'Auth: Token retrieved (Starts with: ${accessToken?.substring(0, 10)}...)',
      );

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Booking/allocate-room");
      final requestBody = json.encode({
        "allocatedRoom": roomNumber,
        "bookRoomMapId": bookRoomMapId,
      });

      print('Request URL: $url');
      print(
        'Request Headers: {"Content-Type": "application/json", "Authorization": "Bearer ***"}',
      );
      print('Request Body (JSON): $requestBody');

      print('Action: Sending POST request...');
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      print('--- [SERVER RESPONSE] ---');
      print('Status Code: ${response.statusCode}');
      print('Raw Response Body: ${response.body}');

      if (response.statusCode == 200) {
        // Check if response is JSON or plain text
        try {
          // Try to parse as JSON first
          final body = json.decode(response.body);
          _successMessage = body['message'] ?? "Room allocated successfully";
        } catch (e) {
          // If parsing fails, it's plain text
          _successMessage = response.body.isNotEmpty
              ? response.body
              : "Room allocated successfully";
        }

        print('Outcome: Success! Message: $_successMessage');
        notifyListeners();

        Future.delayed(const Duration(seconds: 3), () {
          _successMessage = null;
          notifyListeners();
        });

        return true;
      } else {
        // Handle non-200 responses
        String errorMsg;
        try {
          final body = json.decode(response.body);
          errorMsg =
              body['message'] ??
              "Failed to allocate room. Status: ${response.statusCode}";
        } catch (e) {
          errorMsg = response.body.isNotEmpty
              ? response.body
              : "Failed to allocate room. Status: ${response.statusCode}";
        }

        _errorMessage = errorMsg;
        print('Outcome: Failed! Error Message: $_errorMessage');
        notifyListeners();

        Future.delayed(const Duration(seconds: 3), () {
          _errorMessage = null;
          notifyListeners();
        });

        return false;
      }
    } catch (e) {
      print('--- [EXCEPTION THROWN] ---');
      print('Error Type: ${e.runtimeType}');
      print('Error Detail: $e');

      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();

      Future.delayed(const Duration(seconds: 3), () {
        _errorMessage = null;
        notifyListeners();
      });

      return false;
    } finally {
      _isLoading = false;
      print('--- [API CALL END: allocateRoom] ---');
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
