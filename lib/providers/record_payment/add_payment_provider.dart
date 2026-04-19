import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/record_payment/add_payment_request_model.dart';
import '../login/refresh_token_provider.dart';

class AddPaymentProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  AddPaymentResponseModel? _response;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  AddPaymentResponseModel? get response => _response;

  Future<bool> addPayment(AddPaymentRequestModel paymentRequest) async {
    try {
      print("🔵 STEP 1: Starting addPayment process");
      print("📦 Payment Request Data: ${paymentRequest.toJson()}");

      final tokenService = TokenService();
      print("🔵 STEP 2: TokenService initialized");

      print("🔵 STEP 3: Validating access token...");
      final isTokenValid = await tokenService.ensureValidAccessToken();
      print("🔵 STEP 4: Token validation result: $isTokenValid");

      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        print("❌ STEP 5: Token validation failed - $_errorMessage");
        notifyListeners();
        return false;
      }
      print("✅ STEP 5: Token validation successful");

      print("🔵 STEP 6: Reading access token from storage...");
      final accessToken = await tokenService.storage.read(key: 'access_token');
      print(
        "✅ STEP 7: Access token retrieved: ${accessToken?.substring(0, 20)}...",
      );

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      _response = null;
      notifyListeners();
      print("🔵 STEP 8: Loading state set to true");

      final apiUrl = "${BaseUrl.apiUrl}Booking/AddPayment";
      print("🔵 STEP 9: Preparing API request");
      print("📍 API URL: $apiUrl");
      print(
        "📤 Request Headers: ${{'Content-Type': 'application/json', 'Authorization': 'Bearer ${accessToken?.substring(0, 20)}...'}}",
      );

      final requestBody = jsonEncode(paymentRequest.toJson());
      print("📦 Request Body: $requestBody");

      print("🔵 STEP 10: Sending POST request to API...");
      final startTime = DateTime.now();

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: requestBody,
      );

      final endTime = DateTime.now();
      final duration = endTime.difference(startTime).inMilliseconds;
      print("✅ STEP 11: API response received in ${duration}ms");
      print("📥 Response Status Code: ${response.statusCode}");
      print("📥 Response Headers: ${response.headers}");
      print("📥 Raw Response Body: ${response.body}");

      final responseData = json.decode(response.body);
      print("🔵 STEP 12: Response parsed: $responseData");

      if (response.statusCode == 200) {
        print("✅ STEP 13: API call successful (Status 200)");
        _response = AddPaymentResponseModel.fromJson(responseData);
        _successMessage = _response?.message ?? "Payment added successfully.";
        print("✅ STEP 14: Payment added successfully");
        print("💬 Success Message: $_successMessage");
        return true;
      } else {
        print("❌ STEP 13: API call failed with status ${response.statusCode}");
        _errorMessage = responseData['message'] ?? "Failed to add payment.";
        print("❌ Error Message: $_errorMessage");
        print("❌ Full Error Response: $responseData");
        return false;
      }
    } catch (e, stackTrace) {
      print("❌ ERROR: Exception caught in addPayment");
      print("❌ Exception Type: ${e.runtimeType}");
      print("❌ Exception Message: $e");
      print("❌ Stack Trace: $stackTrace");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("❌ Formatted Error Message: $_errorMessage");
      return false;
    } finally {
      _isLoading = false;
      print("🔵 STEP FINAL: Loading state set to false");
      notifyListeners();
    }
  }

  void resetMessages() {
    print("🔵 Resetting messages");
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
    print("✅ Messages reset complete");
  }
}
