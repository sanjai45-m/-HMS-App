// providers/room/create_room_provider.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/room/create_room_request_model.dart';
import '../../models/room/create_room_response_model.dart';
import '../login/refresh_token_provider.dart';

class CreateRoomProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Create single room
  Future<bool> createRoom({
    required int branchId,
    required int roomTypeId,
    required String roomNumber,
    required String description,
    bool status = true, // Default to active
  }) async {
    return await createMultipleRooms(
      branchId: branchId,
      roomTypeId: roomTypeId,
      rooms: [
        RoomDetail(
          roomNumber: roomNumber,
          description: description,
          status: status,
        ),
      ],
    );
  }

  Future<bool> createMultipleRooms({
    required int branchId,
    required int roomTypeId,
    required List<RoomDetail> rooms,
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
      final request = [
        CreateRoomRequest(
          branchId: branchId,
          roomTypeId: roomTypeId,
          rooms: rooms,
        ),
      ];

      final url = Uri.parse("${BaseUrl.apiUrl}Room/CreateRooms");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.map((req) => req.toJson()).toList()),
      );

      debugPrint("🔹 Create Rooms API Response: ${response.statusCode}");
      debugPrint(
        "🔹 Request Body: ${json.encode(request.map((req) => req.toJson()).toList())}",
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final createRoomResponse = CreateRoomResponse.fromJson(responseBody);

        _successMessage = createRoomResponse.message;
        debugPrint("✅ Room created successfully: $_successMessage");

        notifyListeners();
        return true;
      } else {
        final responseBody = json.decode(response.body);
        _errorMessage =
            responseBody['message'] ??
            "Failed to create room. Status: ${response.statusCode}";
        debugPrint("❌ API Error: $_errorMessage");
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint("❌ Exception: $_errorMessage");
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create rooms for multiple branches and room types (bulk creation)
  Future<bool> createRoomsBulk({
    required List<CreateRoomRequest> roomRequests,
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

      final url = Uri.parse("${BaseUrl.apiUrl}Room/CreateRooms");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(roomRequests.map((req) => req.toJson()).toList()),
      );

      debugPrint("🔹 Create Rooms Bulk API Response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final createRoomResponse = CreateRoomResponse.fromJson(responseBody);

        _successMessage = createRoomResponse.message;
        debugPrint("✅ Rooms created successfully: $_successMessage");

        notifyListeners();
        return true;
      } else {
        final responseBody = json.decode(response.body);
        _errorMessage =
            responseBody['message'] ??
            "Failed to create rooms. Status: ${response.statusCode}";
        debugPrint("❌ API Error: $_errorMessage");
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint("❌ Exception: $_errorMessage");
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
