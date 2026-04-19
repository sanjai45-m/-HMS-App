// void_booking_provider.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class VoidBookingProvider with ChangeNotifier {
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

  Future<bool> voidBooking({
    required int bookRoomMapId,
    required String reason,
  }) async {
    debugPrint('Step 1: Starting voidBooking process...');
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();
      debugPrint(
        'Step 2: State initialized (loading started, messages cleared).',
      );

      final tokenService = TokenService();
      debugPrint('Step 3: Checking access token validity...');
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        debugPrint(
          'Step 4a: Token is not valid or failed to refresh. Aborting.',
        );
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      debugPrint('Step 4b: Token is valid. Proceeding.');

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/ViodBookingRoomMap");
      debugPrint('Step 5: Preparing to make API call to $url.');

      final Map<String, dynamic> requestBody = {
        "bookRoomMapId": bookRoomMapId,
        "reason": reason,
      };

      debugPrint(
        'Step 6: Sending POST request with body: ${json.encode(requestBody)}',
      );
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );

      debugPrint('Step 7: Received response from the server.');
      debugPrint('Void Booking Status code: ${response.statusCode}');
      debugPrint('Void Booking Raw response: ${response.body}');

      debugPrint('Step 8: Parsing response body.');
      final body = response.body.isNotEmpty ? json.decode(response.body) : {};

      if (response.statusCode == 200 ) {
        debugPrint(
          'Step 9a: Request successful (status code ${response.statusCode}).',
        );
        _successMessage = body['message'] ?? 'Booking voided successfully.';
        return true;
      } else {
        debugPrint(
          'Step 9b: Request failed (status code ${response.statusCode}).',
        );
        _errorMessage = body['message'] ?? 'Failed to void booking.';
        debugPrint('Backend returned error: $_errorMessage');
        return false;
      }
    } catch (e) {
      debugPrint('Step 10: An exception occurred during the process.');
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint('Exception in voidBooking: $_errorMessage');
      return false;
    } finally {
      debugPrint('Step 11: Finalizing process, setting loading to false.');
      _isLoading = false;
      notifyListeners();
    }
  }
}
