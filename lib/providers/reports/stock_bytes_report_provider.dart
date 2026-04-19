import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/stock_report_request_model.dart';
import '../../models/reports_model/stock_report_response_model.dart';
import '../login/refresh_token_provider.dart';

class StockPdfReportProvider with ChangeNotifier {
  List<ItemTimeline> _stocks = [];
  Pagination? _pagination;
  Uint8List? _pdfBytes;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? get pdfBytes => _pdfBytes;

  late int _itemId;
  String? _activity;
  String? _fromDate;
  String? _toDate;

  List<ItemTimeline> get stocks => _stocks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore =>
      _pagination != null && _page <= (_pagination?.totalPages ?? 0);

  void setFilters({
    required int itemId,
    String? activity,
    String? fromDate,
    String? toDate,
  }) {
    _itemId = itemId;
    _activity = activity;
    _fromDate = fromDate;
    _toDate = toDate;
    notifyListeners();
  }


  Future<Uint8List?> fetchStockPdfReport() async {

    final tokenService = TokenService();
    if (!await tokenService.ensureValidAccessToken()) {
      _errorMessage = "Invalid or expired token";
      notifyListeners();
      return null;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    final request = StockReportRequestModel(
      page: 1,
      limit: 10000,
      itemId: _itemId,
      fromDate: _fromDate,
      toDate: _toDate,
      activity: _activity,
    );

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Report/GetStockReportPDF"),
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
        _errorMessage = "Failed to fetch Item Stock PDF";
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


