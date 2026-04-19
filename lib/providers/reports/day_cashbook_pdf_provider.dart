import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/day_cashbook_model.dart';
import '../login/refresh_token_provider.dart';

class DayCashBookPdfProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? _pdfBytes;
  bool _hasData = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Uint8List? get pdfBytes => _pdfBytes;
  bool get hasData => _hasData;

  Future<Uint8List?> fetchDayCashBookPdf(DayCashBookRequest request) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _hasData = false;
        notifyListeners();
        return null;
      }

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse("${BaseUrl.apiUrl}DayCashBook/GetDayCashBookPdf");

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
        _hasData = response.bodyBytes.isNotEmpty;
        _errorMessage = null;
        notifyListeners();
        return response.bodyBytes;
      } else if (response.statusCode == 404 || response.statusCode == 204) {
        // No data found
        _pdfBytes = null;
        _hasData = false;
        _errorMessage = null;
        notifyListeners();
        return null;
      } else {
        _errorMessage = "Failed to fetch Day CashBook PDF";
        _hasData = false;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _hasData = false;
      notifyListeners();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _pdfBytes = null;
    _hasData = false;
    _errorMessage = null;
    notifyListeners();
  }
}