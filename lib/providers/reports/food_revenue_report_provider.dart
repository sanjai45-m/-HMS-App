import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/branch/branch_list_response_model.dart';
import '../../models/reports_model/food_revenue_response_model.dart';
import '../../models/reports_model/revenue_request_model.dart';
import '../login/refresh_token_provider.dart';

class FoodRevenueReportProvider with ChangeNotifier {
  FoodRevenueReport? _summary;
  List<FoodRevenueDetail> _details = [];
  Pagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;

  String? _status;
  String? _fromDate;
  String? _toDate;

  FoodRevenueReport? get summary => _summary;
  List<FoodRevenueDetail> get details => _details;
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

  Future<void> fetchFoodRevenueReport({bool loadMore = false}) async {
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
      _details.clear();
      _pagination = null;
      _page = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Report/GetFoodRevenue"),
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final data = FoodRevenueReportResponse.fromJson(body);

        _summary = data.report;
        _pagination = data.pagination;

        if (loadMore) {
          _details.addAll(data.report.foodRevenueDetails);
        } else {
          _details = data.report.foodRevenueDetails;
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



