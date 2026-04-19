import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/stay_view/stay_view_model.dart';
import '../login/refresh_token_provider.dart';

class StayViewProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<RoomType>? _roomTypes;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RoomType>? get roomTypes => _roomTypes;

  Future<bool> fetchStayView({DateTime? date}) async {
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
      final selectedDate = date ?? DateTime.now();
      final formattedDate = selectedDate.toIso8601String();
      final url = Uri.parse("${BaseUrl.apiUrl}Booking/GetStayView?Date=$formattedDate");
      final response = await http.get(url, headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      });
      final body = json.decode(response.body);
      if (response.statusCode == 200) {
        if (body is List) {
          _roomTypes = body.map((item) => RoomType.fromJson(item as Map<String, dynamic>)).toList();
          return true;
        }  else {
          _errorMessage = "Invalid response format";
          return false;
        }
      } else {
        _errorMessage = (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch stay view data.";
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

  Map<String, int> getRoomStatusCounts() {
    if (_roomTypes == null) {
      return {};
    }
    final counts = <String, int>{};
    for (var roomType in _roomTypes!) {
      for (var roomDetail in roomType.styViwRoomDetails) {
        final status = roomDetail.roomStatus ?? 'Unknown';
        counts[status] = (counts[status] ?? 0) + 1;
      }
    }
    return counts;
  }

  void clearData() {
    _roomTypes = null;
    _errorMessage = null;
    notifyListeners();
  }
}

