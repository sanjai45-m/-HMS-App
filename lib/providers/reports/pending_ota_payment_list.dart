import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/update_pending_amount_model.dart';
import '../../models/record_payment/add_payment_request_model.dart';
import '../../models/reports_model/pending_ota_list_model.dart';
import '../login/refresh_token_provider.dart';

class PendingOtaSettlementProvider with ChangeNotifier {
  List<PendingOtaSettlementItem> _settlements = [];
  PendingOtaPagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;
  String? _lastRequestKey;

  String? _source;
  String? _search;
  String? _fromDate;
  String? _toDate;
  String? _orderBy;
  String? _order;

  List<PendingOtaSettlementItem> get settlements => _settlements;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore => _pagination != null && _page <= (_pagination?.totalPages ?? 0);

  void setFilters({
    String? source,
    String? search,
    String? fromDate,
    String? toDate,
    String? orderBy,
    String? order,
  }) {
    _source = source;
    _search = search;
    _fromDate = fromDate;
    _toDate = toDate;
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void reset() {
    _settlements.clear();
    _page = 1;
    _pagination = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetch({bool loadMore = false}) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return;
    }

    if (_isLoading) return;

    final accessToken = await tokenService.storage.read(key: 'access_token');
    final int pageToRequest = loadMore ? _page : 1;

    final request = PendingOtaSettlementRequest(
      page: pageToRequest,
      limit: 10,
      source: _source,
      search: _search,
      fromDate: _fromDate,
      toDate: _toDate,
      orderBy: _orderBy,
      order: _order,
    );

    final String currentKey = json.encode(request.toJson());

    if (!loadMore && _lastRequestKey != currentKey) {
      _settlements.clear();
      _pagination = null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse("${BaseUrl.apiUrl}Booking/GetPendingOTASettlement");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final data = PendingOtaSettlementData.fromJson(body['data']);
        _pagination = data.pagination;

        if (loadMore) {
          _settlements.addAll(data.settlements);
          _page = pageToRequest + 1;
        } else {
          _settlements = data.settlements;
          _page = pageToRequest + 1;
        }

        _lastRequestKey = currentKey;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch OTA settlements.";
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}



