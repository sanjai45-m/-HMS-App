import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/foodOrder/order_delivery_model.dart';
import '../login/refresh_token_provider.dart';

class OrderDeliveryProvider with ChangeNotifier {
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

  Future<bool> markOrderAsDelivered({
    required int orderId,
    required bool postToBilling,
    int? bookingRoomMapId,
    required List<PaymentDetail> paymentDetails,
  }) async {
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
      final request = OrderDeliveryRequest(
        orderId: orderId,
        postToBilling: postToBilling,
        bookingRoomMapId: bookingRoomMapId,
        paymentDetails: paymentDetails,
      );
      print(request.toJson());
      final uri = Uri.parse("${BaseUrl.apiUrl}FoodOrder/OrderDelivery");
      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;
      if (response.statusCode == 200 || response.statusCode == 201) {
        bool operationSuccess = false;
        String message = '';

        if (body is Map<String, dynamic>) {
          final deliveryResponse = OrderDeliveryResponse.fromJson(body);
          message = deliveryResponse.message;
          operationSuccess = deliveryResponse.success;
        } else {
          operationSuccess = true;
          message = 'Order marked as delivered successfully';
        }

        _setSuccess(message);
        return operationSuccess;
      } else {
        String errorMsg = ErrorUtils.extractErrorMessage(response);
        if (body is Map<String, dynamic>) {
          errorMsg = body['message'] ?? body['error'] ?? errorMsg;
        }
        _setError(errorMsg);
        return false;
      }
    } catch (e) {
      _setError(ErrorUtils.extractErrorMessage(e));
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
