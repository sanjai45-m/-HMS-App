// providers/room/update_room_provider.dart

import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/room/update_room_request_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateRoomProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Update single room
  Future<bool> updateRoom({
    required int roomId,
    required String roomNumber,
    required int roomTypeId,
    required String description,
    required bool status,
  }) async {
    return await updateMultipleRooms(
      rooms: [
        UpdateRoomRequest(
          roomId: roomId,
          roomNumber: roomNumber,
          roomTypeId: roomTypeId,
          description: description,
          status: status,
        ),
      ],
    );
  }

  // Update multiple rooms
  Future<bool> updateMultipleRooms({
    required List<UpdateRoomRequest> rooms,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse("${BaseUrl.apiUrl}Room/UpdateRooms");

      // Log the request for debugging
      final requestBody = json.encode(
        rooms.map((room) => room.toJson()).toList(),
      );
      log("🔹 Update Rooms API Request: $requestBody");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: requestBody,
      );

      log("🔹 Update Rooms API Response: ${response.statusCode}");
      log("🔹 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final updateRoomResponse = UpdateRoomResponse.fromJson(responseBody);

        _successMessage = updateRoomResponse.message;
        log("✅ Room updated successfully: $_successMessage");

        notifyListeners();
        return true;
      } else {
        final responseBody = json.decode(response.body);
        _errorMessage =
            responseBody['message'] ??
            responseBody['title'] ??
            "Failed to update room. Status: ${response.statusCode}";
        log("❌ API Error: $_errorMessage");
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      log("❌ Exception: $_errorMessage");
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
