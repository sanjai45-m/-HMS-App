// providers/charge/charge_provider.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/charge/charge_model.dart';
import '../../models/service/service_model.dart';
import '../../models/stay_view/stay_view_model.dart';
import '../login/refresh_token_provider.dart';

class ChargeProvider with ChangeNotifier {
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

  Future<bool> postNewCharge({
    required ServiceModel service,
    required RoomBookingDetail reservation,
    required int quantity,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      print("Step 2: Checked token validity. Is token valid? $isTokenValid");

      if (!isTokenValid) {
        print(
          "Step 3: Token is not valid. Setting error message and returning false.",
        );
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      print("Step 4: Retrieved access token.");
      // Create the charge request model
      final chargeRequest = ChargeRequestModel.fromServiceAndReservation(
        service: service,
        reservation: reservation,
        quantity: quantity,
      );

      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/AddServices");

      debugPrint('Posting charge to: $url');
      debugPrint('Charge request: ${json.encode(chargeRequest.toJson())}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(chargeRequest.toJson()),
      );

      debugPrint('Status code: ${response.statusCode}');
      debugPrint('Raw response: ${response.body}');

      final body = response.body.isNotEmpty ? json.decode(response.body) : {};

      if (response.statusCode == 200 ) {
        final chargeResponse = ChargeResponseModel.fromJson(body);
        _successMessage = chargeResponse.message;

        debugPrint('Charge posted successfully: $_successMessage');
        debugPrint('Charge ID: ${chargeResponse.chargeId}');

        return true;
      } else {
        _errorMessage =
            body['message'] ??
            'Failed to post charge. Status: ${response.statusCode}';
        debugPrint('Backend returned error: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint('Exception in postNewCharge: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
