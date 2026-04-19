import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/razorpay/razorpay_Payment_status_model.dart';
import '../login/refresh_token_provider.dart';

class GetPaymentStatusProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  PaymentStatusModel? _paymentStatus;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PaymentStatusModel? get paymentStatus => _paymentStatus;

  Future<bool> fetchPaymentStatus({required String qrCodeId}) async {
    try {
      debugPrint('[PaymentStatus] fetch start qrCodeId=$qrCodeId');

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.qrUrl}Status");
      debugPrint('[PaymentStatus] POST $url body={"qrCodeId":"$qrCodeId"}'); // <-- add

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: jsonEncode({"qrCodeId": qrCodeId}),
      );
      debugPrint('[PaymentStatus] response status=${response.statusCode} body=${response.body}'); // <-- add

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        _paymentStatus = PaymentStatusModel.fromJson(jsonBody);
        debugPrint('[PaymentStatus] parsed status=${_paymentStatus?.status} paidAt=${_paymentStatus?.paidAt}'); // <-- add

        return true;
      }

      _errorMessage = "Failed to fetch payment status.";
      return false;
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint('[PaymentStatus] error: $e'); // <-- add

      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _paymentStatus = null;
    _errorMessage = null;
    notifyListeners();
  }
}

