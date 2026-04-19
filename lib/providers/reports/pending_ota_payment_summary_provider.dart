import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/pending_ota_payment_summary_model.dart';
import '../login/refresh_token_provider.dart';

class PendingOtaSourceSummaryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  PendingOtaSourceSummaryResponse? _response;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PendingOtaSourceSummaryResponse? get response => _response;

  Future<bool> fetchPendingOtaSourceSummary({
    DateTime? from,
    DateTime? to,
  }) async {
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
      notifyListeners();

      final Map<String, String> queryParams = {};

      if (from != null) {
        queryParams['from'] = _formatDate(from);
      }

      if (to != null) {
        queryParams['to'] = _formatDate(to);
      }

      final uri = Uri.parse("${BaseUrl.apiUrl}Booking/GetPendingOTASourceSummary")
          .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $accessToken',
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _response = PendingOtaSourceSummaryResponse.fromJson(body);
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch OTA source summary.";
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

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y-$m-$d";
  }

  void clear() {
    _errorMessage = null;
    _response = null;
    notifyListeners();
  }
}




