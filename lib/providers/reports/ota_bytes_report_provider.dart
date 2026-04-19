import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../core/utils/constant.dart'; // Adjust path to your BaseUrl
import '../login/refresh_token_provider.dart'; // Adjust path to your TokenService

class OtaReportPdfProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<Uint8List?> fetchOtaReportPdf({
    required DateTime fromDate,
    required DateTime toDate,
    String? otaName,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return null;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Report/ota-report-pdf");

      final requestBody = {
        "fromDate": DateFormat('yyyy-MM-dd').format(fromDate),
        "toDate": DateFormat('yyyy-MM-dd').format(toDate),
        "otaName": otaName,
      };

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        try {
          final body = json.decode(response.body);
          _errorMessage = body['message'] ?? "Failed to download PDF";
        } catch (_) {
          _errorMessage = "Failed to download PDF. Status: ${response.statusCode}";
        }
        return null;
      }
    } catch (e) {
      _errorMessage = "An error occurred: $e";
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}