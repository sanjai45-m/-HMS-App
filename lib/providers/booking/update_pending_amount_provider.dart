import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/update_pending_amount_model.dart';
import '../../models/record_payment/add_payment_request_model.dart';
import '../login/refresh_token_provider.dart';

class UpdatePendingAmountProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updatePendingAmount(
      UpdatePendingAmountModel model,
      ) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final uri = Uri.parse(
        "${BaseUrl.apiUrl}Booking/UpdatePendingAmount",
      ).replace(
        queryParameters: {
          "BookingRoomMapId": model.bookingRoomMapId.toString(),
          "Amount": model.amount.toString(),
          if (model.paidWithProperty != null)
            "PaidwithProperty": model.paidWithProperty.toString(),
        },
      );

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage =
            body['message'] ?? "Pending amount updated successfully.";
        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to update pending amount.";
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

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}


