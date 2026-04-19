import 'package:flutter/cupertino.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class CreateRazorpayOrderId with ChangeNotifier {
  String? _error;
  bool _isLoading = false;
  String? _successMessage;
  String? _orderId;

  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String? get error => _error;
  String? get successMessage => _successMessage;
  String? get orderId => _orderId;

  Future<bool> createRazorpayOrderId(int amountInPaise) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _error = "Authentication failed";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _error = null;
      _successMessage = null;
      _orderId = null;
      notifyListeners();

      final Uri url = Uri.parse("${BaseUrl.apiUrl}Payment/CreateOrder");

      final Map<String, dynamic> payload = {
        'Amount': amountInPaise,
        'Currency': 'INR'
      };

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      _isLoading = false;

      if (response.statusCode >= 200 ) {
        final responseData = json.decode(response.body) as Map<String, dynamic>;

        final String? oid = (responseData['orderId'] ??
            responseData['order_id'] ??
            responseData['orderID'])?.toString();

        _orderId = oid;
        _successMessage = responseData['message']?.toString() ?? "Order created successfully";
        notifyListeners();

        if (_orderId != null && _orderId!.isNotEmpty) {
          return true;
        } else {
          _error = "Order created but response missing order id";
          notifyListeners();
          return false;
        }
      } else {
        String msg = "Failed to create order";
        try {
          final body = json.decode(response.body);
          if (body is Map && (body['message'] != null)) {
            msg = body['message'].toString();
          } else if (response.body.isNotEmpty) {
            msg = response.body;
          }
        } catch (_) {}
        _error = msg;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = ErrorUtils.extractErrorMessage(e.toString());
      notifyListeners();
      return false;
    }
  }
}
