import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/room_availability/get_all_room_availability_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllRoomAvailabilityProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<RoomTypeAvailabilityModel>? _getRoomTypeAvailabilityData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RoomTypeAvailabilityModel>? get getRoomTypeAvailabilityData =>
      _getRoomTypeAvailabilityData;

  Future<bool> getAllRoomAvailability({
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

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}RoomAvailability/GetAllRoomAvailability"
            "?fromDate=$checkInDate&toDate=$checkOutDate",
      );

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _getRoomTypeAvailabilityData =
            (body as List<dynamic>).map((jsonItem) =>
                RoomTypeAvailabilityModel.fromJson(jsonItem)).toList();

        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to fetch room availability.";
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
}

