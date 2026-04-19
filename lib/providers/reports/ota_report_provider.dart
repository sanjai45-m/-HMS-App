import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/ota_report_request.dart';
import '../login/refresh_token_provider.dart';

class OtaReportProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isReportLoading = false;
  String? _errorMessage;
  OtaReportResponse? _otaReport;
  String? _selectedOtaName;

  bool get isLoading => _isLoading;
  bool get isReportLoading => _isReportLoading;
  String? get errorMessage => _errorMessage;
  OtaReportResponse? get otaReport => _otaReport;
  String? get selectedOtaName => _selectedOtaName;

  void _log(String message) {
    debugPrint('🟢 OTA_REPORT_PROVIDER → $message');
  }

  void selectOta(String? otaName) {
    _log('OTA selected: $otaName');
    _selectedOtaName = otaName;
    notifyListeners();
  }

  void clearSelection() {
    _log('OTA selection cleared');
    _selectedOtaName = null;
    notifyListeners();
  }

  Future<bool> fetchOtaReport({
    required DateTime fromDate,
    required DateTime toDate,
    String? otaName,
  }) async {
    print("🚀 Starting fetchOtaReport...");
    print("📅 Input fromDate: $fromDate");
    print("📅 Input toDate: $toDate");
    print("🏨 Input otaName: $otaName");

    try {
      print("🔑 Initializing TokenService...");
      final tokenService = TokenService();

      print("🔄 Checking if access token is valid...");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        print("❌ Token is invalid or expired.");
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        print("📤 Notifying listeners due to session expiry.");
        return false;
      }

      print("✅ Token is valid. Fetching access token...");
      final accessToken = await tokenService.storage.read(key: 'access_token');
      if (accessToken == null) {
        print("⚠️ Access token is null even after validation!");
      }
      print(
        "🔑 Access token (first 20 chars): ${accessToken?.substring(0, 20)}...",
      );

      _isReportLoading = true;
      _errorMessage = null;
      notifyListeners();
      print("⏳ Set loading state to true and cleared error.");

      final fromDateString = DateTime(
        fromDate.year,
        fromDate.month,
        fromDate.day,
      ).toIso8601String();

      final toDateString = DateTime(
        toDate.year,
        toDate.month,
        toDate.day,
        23,
        59,
        59,
      ).toIso8601String();

      print("🕒 Formatted fromDate (UTC ISO): $fromDateString");
      print("🕒 Formatted toDate (UTC ISO): $toDateString");

      final url = Uri.parse("${BaseUrl.apiUrl}Report/ota-report");
      print("🌐 API URL: $url");

      final request = OtaReportRequest(
        fromDate: fromDateString,
        toDate: toDateString,
        otaName: otaName,
      );
      print("📦 Request body (as JSON): ${json.encode(request.toJson())}");

      print("📤 Sending POST request to OTA report endpoint...");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      print("📨 Received response:");
      print("   Status Code: ${response.statusCode}");
      print("   Response Body: ${response.body}");

      final body = json.decode(response.body);
      print("📄 Parsed JSON response body.");

      if (response.statusCode == 200) {
        if (body is Map<String, dynamic>) {
          print("✅ Successful response. Parsing to OtaReportResponse...");
          _otaReport = OtaReportResponse.fromJson(body);
          print("📊 OTA report data successfully loaded.");
          return true;
        } else {
          _errorMessage = "Invalid response format";
          print("❌ Response body is not a JSON object.");
          return false;
        }
      } else {
        _errorMessage =
            (body is Map<String, dynamic> && body['message'] != null)
            ? body['message'] as String
            : "Failed to fetch OTA report.";
        print("❌ API returned non-200 status. Error message: $_errorMessage");
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("💥 Exception occurred while fetching OTA report:");
      print("   Error: $_errorMessage");
      print("   Exception: $e");
      print("   Stack trace: $stackTrace");
      return false;
    } finally {
      _isReportLoading = false;
      notifyListeners();
      print("✅ fetchOtaReport completed. Loading state reset.");
    }
  }

  void clearData() {
    _log('Clearing OTA report data');
    _otaReport = null;
    _errorMessage = null;
    _selectedOtaName = null;
    notifyListeners();
  }
}
