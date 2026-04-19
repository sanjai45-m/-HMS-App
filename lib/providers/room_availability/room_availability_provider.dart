import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/room_availability/room_availability_model.dart';
import '../login/refresh_token_provider.dart';

class RoomAvailabilityProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  RoomAvailabilityResponse? _roomAvailabilityData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RoomAvailabilityResponse? get roomAvailabilityData => _roomAvailabilityData;

  Future<bool> checkRoomAvailability({
    required int branchId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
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
      notifyListeners();

      final checkInStr = _formatDate(checkInDate);
      final checkOutStr = _formatDate(checkOutDate);

      final url = Uri.parse("${BaseUrl.apiUrl}UpdateRate/CheckAvailablityByBranch?BranchId=$branchId&CheckInDate=$checkInStr&CheckOutDate=$checkOutStr",);

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _roomAvailabilityData = RoomAvailabilityResponse.fromJson(body);
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to check room availability.";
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

  /// Helper method to format date as string (adjust format as needed)
  String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  /// Get available room types that have clean rooms
  List<AvailableRoomType> get availableRoomTypesWithCleanRooms {
    if (_roomAvailabilityData == null) return [];

    return _roomAvailabilityData!.availableCount
        .where(
          (roomType) =>
              roomType.hasCleanRooms && roomType.totalAvalableRooms > 0,
        )
        .toList();
  }

  /// Get room type by ID
  AvailableRoomType? getRoomTypeById(int roomTypeId) {
    if (_roomAvailabilityData == null) return null;

    try {
      return _roomAvailabilityData!.availableCount.firstWhere(
        (roomType) => roomType.roomTypeId == roomTypeId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get clean rooms for a specific room type
  List<RoomDetail> getCleanRoomsByRoomTypeId(int roomTypeId) {
    final roomType = getRoomTypeById(roomTypeId);
    return roomType?.cleanRooms ?? [];
  }

  /// Clear all data
  void clearData() {
    _roomAvailabilityData = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Reset error message
  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }
}
