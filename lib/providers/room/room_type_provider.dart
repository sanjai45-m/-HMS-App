import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/room/api_room_type_model.dart'; // Updated import
import '../login/refresh_token_provider.dart';

class RoomTypeProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<ApiRoomType> _roomTypes = []; // Changed to ApiRoomType
  int? _selectedBranchId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ApiRoomType> get roomTypes => _roomTypes; // Changed to ApiRoomType
  int? get selectedBranchId => _selectedBranchId;

  /// Fetches all room types for a specific branch
  Future<bool> fetchAllRoomTypes({int? branchId}) async {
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
      _selectedBranchId = branchId;
      notifyListeners();

      // Build URL with optional branchId
      String urlString = "${BaseUrl.apiUrl}RoomType/GetAllRoomType";
      if (branchId != null) {
        urlString += "?BranchId=$branchId";
      }

      final url = Uri.parse(urlString);

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _roomTypes = RoomTypeResponse.fromJson(body).roomTypes;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch room types.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get room types by status (active/inactive)
  List<ApiRoomType> getRoomTypesByStatus(bool isActive) {
    return _roomTypes.where((roomType) => roomType.status == isActive).toList();
  }

  /// Get available room types (with available rooms)
  List<ApiRoomType> getAvailableRoomTypes() {
    return _roomTypes
        .where((roomType) => roomType.status && roomType.totalRooms > 0)
        .toList();
  }

  /// Find room type by ID
  ApiRoomType? getRoomTypeById(int roomTypeId) {
    try {
      return _roomTypes.firstWhere(
        (roomType) => roomType.roomTypeId == roomTypeId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Clear provider data
  void clearData() {
    _roomTypes = [];
    _errorMessage = null;
    _selectedBranchId = null;
    notifyListeners();
  }
}
