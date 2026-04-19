import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundry_request/mark_delivered_model.dart';
import '../login/refresh_token_provider.dart';

class LaundryDeliveryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess(String? msg) {
    _successMessage = msg;
    notifyListeners();
  }

  Future<bool> markAsDelivered({required int laundryRequestId}) async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        _setLoading(false);
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      // Create the URI with query parameter
      final uri = Uri.parse("${BaseUrl.apiUrl}LaundryRequest/MarkAsDelivered")
          .replace(
            queryParameters: {"laundryRequestId": laundryRequestId.toString()},
          );

      print('API URL: $uri');
      print('Laundry Request ID: $laundryRequestId');

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      // Check if response is successful
      if (response.statusCode == 200 || response.statusCode == 201) {
        Map<String, dynamic>? body;

        try {
          body = json.decode(response.body) as Map<String, dynamic>?;
        } catch (e) {
          print('Error parsing JSON: $e');
        }

        String message = 'Laundry Request marked as delivered successfully';

        if (body != null) {
          final deliveryResponse = MarkDeliveredResponse.fromJson(body);
          message = deliveryResponse.message;
        }

        _setSuccess(message);
        return true;
      } else {
        // Handle error response
        String errorMsg = 'Failed to mark laundry as delivered';

        try {
          final body = json.decode(response.body);
          if (body is Map<String, dynamic>) {
            errorMsg = body['message'] ?? body['error'] ?? errorMsg;
          } else if (body is String) {
            errorMsg = body;
          }
        } catch (e) {
          errorMsg = 'HTTP ${response.statusCode}: ${response.reasonPhrase}';
        }

        _setError(errorMsg);
        return false;
      }
    } catch (e) {
      final errorMsg = ErrorUtils.extractErrorMessage(e);
      _setError(errorMsg);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
