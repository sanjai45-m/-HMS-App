import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/request_response_model.dart';
import '../../models/reports_model/revenue_request_model.dart';
import '../login/refresh_token_provider.dart';

class RevenueReportProvider with ChangeNotifier {
  List<RoomRevenueDetail> _revenue = [];
  Pagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;

  String? _status;
  String? _fromDate;
  String? _toDate;

  List<RoomRevenueDetail> get revenue => _revenue;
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


  Future<void> fetchRevenueReport({bool loadMore = false}) async {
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

    final request = RevenueRequestModel(
      page: pageToRequest,
      limit: 30,
      fromDate: _fromDate,
      toDate: _toDate,
      status: _status,
    );

    if (!loadMore) {
      _revenue.clear();
      _pagination = null;
      _page = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Report/GetRoomRevenue"),
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final data = RoomRevenueResponse.fromJson(body);
        _pagination = data.pagination;

        if (loadMore) {
          _revenue.addAll(data.roomDetails.roomRevenueDetails);
        } else {
          _revenue = data.roomDetails.roomRevenueDetails;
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


