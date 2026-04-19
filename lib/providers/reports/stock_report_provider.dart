import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/stock_report_request_model.dart';
import '../../models/reports_model/stock_report_response_model.dart';
import '../login/refresh_token_provider.dart';

class StockReportProvider with ChangeNotifier {
  List<ItemTimeline> _stocks = [];
  Pagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;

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


  Future<void> fetchStockReport({bool loadMore = false}) async {
    if (_isLoading) return;

    final tokenService = TokenService();
    if (!await tokenService.ensureValidAccessToken()) {
      _errorMessage = "Invalid or expired token";
      notifyListeners();
      return;
    }

    final accessToken =
    await tokenService.storage.read(key: 'access_token');

    final pageToRequest = loadMore ? _page : 1;

    final request = StockReportRequestModel(
      page: pageToRequest,
      limit: 30,
      itemId: _itemId,
      fromDate: _fromDate,
      toDate: _toDate,
      activity: _activity,
    );

    if (!loadMore) {
      _stocks.clear();
      _pagination = null;
      _page = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Report/GetStockReport"),
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final data = ItemTimelineResponse.fromJson(body);
        _pagination = data.pagination;

        if (loadMore) {
          _stocks.addAll(data.timeLine);
        } else {
          _stocks = data.timeLine;
        }

        _page++;
      } else {
        _errorMessage = body['message'] ?? "Request failed";
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}


