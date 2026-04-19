import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/ota_settlement_model.dart';
import '../../models/reports_model/pending_ota_payment_summary_model.dart';
import '../login/refresh_token_provider.dart';


class MarkOtaSettlementProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> markAsDone(MarkOtaSettlementRequest request) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final base = "${BaseUrl.apiUrl}Booking/MarkOTASettlementAsDone";

      final bookingQuery = request.bookingIds
          .map((e) => "bookingId=$e")
          .join("&");

      final uri = Uri.parse("$base?$bookingQuery");

      final body = request.toBody();

      debugPrint("===== MARK OTA SETTLEMENT REQUEST =====");
      debugPrint("URL: $uri");
      debugPrint("BODY: ${json.encode(body)}");
      debugPrint("======================================");

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      debugPrint("===== MARK OTA SETTLEMENT RESPONSE =====");
      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Raw Body: ${response.body}");
      debugPrint("=======================================");

      final decoded = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = decoded['message'] ?? "Settlement marked as done.";
        return true;
      } else {
        _errorMessage = decoded['message'] ?? "Failed to mark settlement.";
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



  void reset() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
