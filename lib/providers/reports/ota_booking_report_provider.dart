import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/ota_booking_pdf_model.dart';
import '../login/refresh_token_provider.dart';

class OTABookingReportProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? _pdfBytes;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Uint8List? get pdfBytes => _pdfBytes;

  Future<Uint8List?> fetchOTABookingReportPdf(
    OTABookingPdfModel request,
  ) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return null;
      }

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse("${BaseUrl.apiUrl}Report/ota-booking-pdf");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        _pdfBytes = response.bodyBytes;
        notifyListeners();
        return response.bodyBytes;
      } else {
        _errorMessage = "Failed to fetch OTA Booking PDF";
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Uint8List?> fetchRevenueAndExpenseReport(
    RevenueAndExpenseReportModel request,
  ) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return null;
      }

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse("${BaseUrl.apiUrl}Report/RevenueAndExpenseReport");
      print("url:$url");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        _pdfBytes = response.bodyBytes;
        notifyListeners();
        return response.bodyBytes;
      } else {
        _errorMessage = "Failed to fetch Revenue And Expense PDF";
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
