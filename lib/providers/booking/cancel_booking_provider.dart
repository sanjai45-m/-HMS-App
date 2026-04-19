// cancel_booking_provider.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class CancelBookingProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<bool> cancelBooking({
    required int bookRoomMapId,
    required String reason,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/CancelBookingRoomMap");

      final Map<String, dynamic> requestBody = {
        "bookRoomMapId": bookRoomMapId,
        "reason": reason,
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );

      debugPrint('Cancel Booking Status code: ${response.statusCode}');
      debugPrint('Cancel Booking Raw response: ${response.body}');

      final body = response.body.isNotEmpty ? json.decode(response.body) : {};

      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage = body['message'] ?? 'Booking cancelled successfully.';
        return true;
      } else {
        _errorMessage = body['message'] ?? 'Failed to cancel booking.';
        debugPrint('Backend returned error: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint('Exception in cancelBooking: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
