import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/ota_booking_pdf_model.dart';
import '../login/refresh_token_provider.dart';

class LaundryInvoiceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? _pdfBytes;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Uint8List? get pdfBytes => _pdfBytes;

  Future<Uint8List?> fetchLaundryInvoicePdf(int invoiceId) async {
    try {
      print("---- Laundry PDF API START ----");
      print("Invoice ID: $invoiceId");

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      print("Token valid: $isTokenValid");

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        print("Token invalid");
        notifyListeners();
        return null;
      }

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      print("Access token exists: ${accessToken != null}");

      final url = Uri.parse(
          "${BaseUrl.apiUrl}LaundryInvoice/LaundryInvoicePdf/$invoiceId");

      print("Request URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      print("Response status: ${response.statusCode}");
      print("Response length: ${response.bodyBytes.length}");

      if (response.statusCode == 200) {
        _pdfBytes = response.bodyBytes;

        print("PDF received successfully");
        print("PDF bytes size: ${_pdfBytes?.length}");

        notifyListeners();
        return response.bodyBytes;
      } else {
        print("API failed with body:");
        print(response.body);

        _errorMessage = "Failed to fetch Laundry Invoice PDF";
        notifyListeners();
        return null;
      }
    } catch (e, stack) {
      print("PDF FETCH ERROR:");
      print(e);
      print(stack);

      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
      print("---- Laundry PDF API END ----");
    }
  }

}
