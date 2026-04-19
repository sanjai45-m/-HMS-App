import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import 'package:flutter/foundation.dart';
import '../login/refresh_token_provider.dart';

import 'dart:typed_data';

class GetBookingInvoiceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? _pdfBytes;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Uint8List? get pdfBytes => _pdfBytes;

  Future<bool> fetchBookingInvoice(int bookingId) async {
    _isLoading = true;
    _errorMessage = null;
    _pdfBytes = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final url = Uri.parse("${BaseUrl.apiUrl}Booking/download-booking-pdf/$bookingId");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        _pdfBytes = response.bodyBytes;
        return true;
      } else {
        _errorMessage = "Failed to Fetch Booking Invoice PDF.";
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
}


