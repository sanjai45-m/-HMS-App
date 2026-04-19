// providers/update_rate/update_rate_provider.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/updaterate/modify_room_rate_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateRoomRateProvider with ChangeNotifier {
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

  Future<bool> updateRoomRates({
    required List<UpdateRateRequestModel> updateRateRequests,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      debugPrint("Checked token validity. Is token valid? $isTokenValid");

      if (!isTokenValid) {
        debugPrint(
          "Token is not valid. Setting error message and returning false.",
        );
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      debugPrint("Retrieved access token.");

      final Uri url = Uri.parse("${BaseUrl.apiUrl}UpdateRate/UpdateRate");

      final List<Map<String, dynamic>> requestBody = updateRateRequests
          .map((request) => request.toJson())
          .toList();

      debugPrint('Posting update rates to: $url');
      debugPrint('Update rate request: ${json.encode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );

      debugPrint('Status code: ${response.statusCode}');
      debugPrint('Raw response: ${response.body}');

      final body = response.body.isNotEmpty ? json.decode(response.body) : {};

      if (response.statusCode == 200 || response.statusCode == 201) {
        final updateRateResponse = UpdateRateResponseModel.fromJson(body);
        _successMessage = updateRateResponse.message;

        debugPrint('Rates updated successfully: $_successMessage');
        return true;
      } else {
        _errorMessage =
            body['message'] ??
            'Failed to update rates. Status: ${response.statusCode}';
        debugPrint('Backend returned error: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint('Exception in updateRoomRates: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  UpdateRateRequestModel createUpdateRateRequest({
    required int roomTypeId,
    required double newPrice,
    required double discountPercentage,
    required DateTime effectiveDate,
  }) {
    return UpdateRateRequestModel(
      roomTypeId: roomTypeId,
      price: newPrice,
      date: effectiveDate,
      discountPercentage: discountPercentage,
    );
  }
}
