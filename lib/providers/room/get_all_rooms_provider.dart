// providers/room/get_all_rooms_provider.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../models/room/get_all_rooms_with_details_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllRoomsProvider with ChangeNotifier {
  List<GetAllRoomsWithDetailsModel> _allRooms = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<GetAllRoomsWithDetailsModel> get allRooms => _allRooms;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<GetAllRoomsWithDetailsModel> getRoomsByRoomTypeAndBranch(
    int roomTypeId,
    int branchId,
  ) {
    return _allRooms
        .where(
          (room) =>
              room.roomTypeDetails.roomTypeId == roomTypeId &&
              room.branchDetails.branchId == branchId &&
              room.roomStatus == true,
        )
        .toList();
  }

  List<GetAllRoomsWithDetailsModel> getRoomsByRoomTypeId(int roomTypeId) {
    return _allRooms
        .where((room) => room.roomTypeDetails.roomTypeId == roomTypeId)
        .toList();
  }

  List<GetAllRoomsWithDetailsModel> getRoomsByBranchId(int branchId) {
    return _allRooms
        .where((room) => room.branchDetails.branchId == branchId)
        .toList();
  }

  List<GetAllRoomsWithDetailsModel> getRoomsByBranchAndRoomType(
    int branchId,
    int roomTypeId,
  ) {
    return _allRooms
        .where(
          (room) =>
              room.branchDetails.branchId == branchId &&
              room.roomTypeDetails.roomTypeId == roomTypeId,
        )
        .toList();
  }

  List<GetAllRoomsWithDetailsModel> getAvailableRoomsByRoomType(
    int roomTypeId, [
    int? branchId,
  ]) {
    if (branchId != null) {
      return _allRooms
          .where(
            (room) =>
                room.roomTypeDetails.roomTypeId == roomTypeId &&
                room.branchDetails.branchId == branchId &&
                room.roomStatus == true,
          )
          .toList();
    } else {
      return _allRooms
          .where(
            (room) =>
                room.roomTypeDetails.roomTypeId == roomTypeId &&
                room.roomStatus == true,
          )
          .toList();
    }
  }

  Future<bool> fetchAllRoomsWithDetails({
    String baseUrl = BaseUrl.apiUrl,
  }) async {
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

    try {
      final url = Uri.parse('${baseUrl}Room/GetAllRoomsWithDetails');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
      );

      _isLoading = false;

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          _errorMessage = 'Empty response from server';
          notifyListeners();
          return false;
        }

        try {
          final List<dynamic> responseData = json.decode(response.body);

          _allRooms = responseData.map((roomJson) {
            try {
              return GetAllRoomsWithDetailsModel.fromJson(
                roomJson as Map<String, dynamic>,
              );
            } catch (e) {
              rethrow;
            }
          }).toList();

          for (var room in _allRooms) {
            print(
              '🏨 Room: ${room.roomNumber} | Type: ${room.roomTypeDetails.roomTypeName} (ID: ${room.roomTypeDetails.roomTypeId}) | Branch: ${room.branchDetails.branchId}',
            );
          }

          notifyListeners();
          return true;
        } catch (parseError) {
          _errorMessage = 'Failed to parse room data: $parseError';

          notifyListeners();
          return false;
        }
      } else {
        _errorMessage =
            'Failed to load rooms: ${response.statusCode} - ${response.reasonPhrase}';

        notifyListeners();
        return false;
      }
    } catch (error) {
      _isLoading = false;
      _errorMessage = 'Network error: $error';

      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
