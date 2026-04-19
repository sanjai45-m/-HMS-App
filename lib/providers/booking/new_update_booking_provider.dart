import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/new_update_booking_model.dart';
import '../../models/booking/update_booking_model.dart';
import '../login/refresh_token_provider.dart';

class NewUpdateBookingProvider with ChangeNotifier {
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

  Future<bool> newUpdateBooking(NewUpdateBookingModel booking) async {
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
      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/UpdateBooking");
      final requestBody = json.encode(booking.toJson());
      print('Update Booking JSON Body: $requestBody');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );
      print("API STEP A - Request sent");
      print('Update Booking Status code: ${response.statusCode}');
      print('Update Booking Raw response: ${response.body}');

      Map<String, dynamic> body = {};
      try {
        if (response.body.isNotEmpty) {
          body = json.decode(response.body);
        }
      } catch (e) {
        print("JSON PARSE FAILED");
      }

      print("API STEP B - Response received ${response.statusCode}");

      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? 'Booking updated successfully.';
        return true;
      } else {
        _errorMessage = body['message'] ?? 'Failed to update booking.';
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print('Exception in updateBooking: $_errorMessage');
      print("API STEP ERROR - $e");

      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

