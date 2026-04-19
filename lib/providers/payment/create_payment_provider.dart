import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/payment/create_payment_model.dart';
import '../login/refresh_token_provider.dart';

class CreatePaymentProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createPayment({
    required int employeeId,
    required double amount,
    required String paymentMode,
    required String paymentType,
    required String transactionDate,
    String? remarks,
    int? salaryTransactionId,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Salary/createOrUpdate");

      final request = CreatePaymentRequest(
        salaryTransactionId: salaryTransactionId,
        employeeId: employeeId,
        amount: amount,
        paymentMode: paymentMode,
        paymentType: paymentType,
        remarks: remarks,
        transactionDate: transactionDate,
      );

      print('--- Create/Update Payment Request ---');
      print('URL: $url');
      print(
        'Headers: {"Content-Type": "application/json", "Authorization": "Bearer $accessToken"}',
      );
      print('Body: ${json.encode(request.toJson())}');
      print('-------------------------------------');

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      print('--- Create/Update Payment Response ---');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('--------------------------------------');

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);

        // Since the API returns just 'true' for success
        if (responseBody == true) {
          _successMessage = salaryTransactionId != null
              ? 'Payment updated successfully'
              : 'Payment created successfully';
          _errorMessage = null;
          notifyListeners();
          return true;
        } else {
          _errorMessage = salaryTransactionId != null
              ? "Failed to update payment"
              : "Failed to create payment";
          _successMessage = null;
          notifyListeners();
          return false;
        }
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            (salaryTransactionId != null
                ? "Failed to update payment. Status: ${response.statusCode}"
                : "Failed to create payment. Status: ${response.statusCode}");
        _successMessage = null;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}
