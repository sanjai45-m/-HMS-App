import 'dart:convert';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import '../../core/utils/error_utils.dart';
import '../../models/razorpay/razorpay_response_model.dart';
import '../login/refresh_token_provider.dart';

class RazorpayResponseProvider with ChangeNotifier {
  RazorpayResponseModel? razorpayResponse;
  String? _error;
  bool _isLoading = false;
  String? _successMessage;

  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String? get error => _error;
  String? get successMessage => _successMessage;

  Future<bool> razorpayResponseProvider(RazorpayResponseModel responseModel) async {
    try {

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _error = null;
      notifyListeners();

      Uri url = Uri.parse("${BaseUrl.apiUrl}Payment/VerifyPayment");
      String jsonBody = json.encode(responseModel.toJson());

      var response = await http.post(
          url,
          body: jsonBody,
          headers: {"Authorization": "Bearer $accessToken",
            "Content-Type": "application/json",}
      );

      _isLoading = false;
      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = responseData['message'] ?? "Successfully Paid!";
        notifyListeners();
        return true;
      } else {
        _error = json.decode(response.body)['message'] ?? "Failed to Pay ";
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