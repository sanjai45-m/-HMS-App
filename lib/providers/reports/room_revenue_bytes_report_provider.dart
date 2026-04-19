import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/revenue_request_model.dart';
import '../../models/reports_model/stock_report_request_model.dart';
import '../../models/reports_model/stock_report_response_model.dart';
import '../login/refresh_token_provider.dart';

class RoomRevenueBytesReportProvider with ChangeNotifier {
  Pagination? _pagination;
  Uint8List? _pdfBytes;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? get pdfBytes => _pdfBytes;

  String? _status;
  String? _fromDate;
  String? _toDate;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore =>
      _pagination != null && _page <= (_pagination?.totalPages ?? 0);

  void setFilters({
    String? status,
    String? fromDate,
    String? toDate,
  }) {
    _status = status;
    _fromDate = fromDate;
    _toDate = toDate;
    notifyListeners();
  }


  Future<Uint8List?> fetchRoomRevenuePdfReport() async {

    final tokenService = TokenService();
    if (!await tokenService.ensureValidAccessToken()) {
      _errorMessage = "Invalid or expired token";
      notifyListeners();
      return null;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    final request = RevenueRequestModel(
      page: 1,
      limit: 10000,
      fromDate: _fromDate,
      toDate: _toDate,
      status: _status,
    );

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Report/GetRoomRevenuePdf"),
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },

        body: json.encode(request.toJson()),
      );
      debugPrint(response.headers['content-type']);
      if (response.statusCode == 200) {
        _pdfBytes = response.bodyBytes;
        notifyListeners();
        return response.bodyBytes;
      } else {
        _errorMessage = "Failed to fetch Room Revenue PDF";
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


