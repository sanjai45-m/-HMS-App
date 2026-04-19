import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/arrival_report/arrival_report_request_model.dart';
import '../login/refresh_token_provider.dart';

class ArrivalReportProvider with ChangeNotifier {
  List<BookingItem> _arrivalReports = [];
  Pagination? _arrivalPagination;

  List<BookingItem> _stayOverReports = [];
  Pagination? _stayOverPagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;
  String? _lastRequestKey;

  int? _bookingStatusId = 1;
  int? _branchId;
  int? _roomTypeId;
  int? _stayDuration;
  String? _bookingSource;
  String? _paymentStatus;
  String? _fromDate;
  String? _toDate;
  String _reportType = "Arrival";
  String? _arrivalDateFilter;
  String? _departureDateFilter;

  List<BookingItem> get arrivalReports => _arrivalReports;
  List<BookingItem> get stayOverReports => _stayOverReports;
  Pagination? get arrivalPagination => _arrivalPagination;
  Pagination? get stayOverPagination => _stayOverPagination;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasMoreArrival =>
      _arrivalPagination != null &&
      _page <= (_arrivalPagination?.totalPages ?? 0);

  bool get hasMoreStayOver =>
      _stayOverPagination != null &&
      _page <= (_stayOverPagination?.totalPages ?? 0);

  void setFilters({
    int? bookingStatusId,
    int? branchId,
    int? roomTypeId,
    int? stayDuration,
    String? bookingSource,
    String? paymentStatus,
    String? fromDate,
    String? toDate,
    required String reportType,
    String? arrivalDateFilter,
    String? departureDateFilter,
  }) {
    _bookingStatusId = bookingStatusId ?? 1;
    _branchId = branchId;
    _roomTypeId = roomTypeId;
    _stayDuration = stayDuration;
    _bookingSource = bookingSource;
    _paymentStatus = paymentStatus;
    _fromDate = fromDate;
    _toDate = toDate;
    _reportType = reportType;
    _arrivalDateFilter = arrivalDateFilter;
    _departureDateFilter = departureDateFilter;

    notifyListeners();
  }

  Future<void> fetchArrivalReport({bool loadMore = false}) async {
    if (_isLoading) return;

    final tokenService = TokenService();
    if (!await tokenService.ensureValidAccessToken()) {
      _errorMessage = "Invalid or expired token";
      notifyListeners();
      return;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');
    if (accessToken == null) {
      _errorMessage = "No access token found";
      notifyListeners();
      return;
    }

    final pageToRequest = loadMore ? _page : 1;

    final request = ArrivalReportRequest(
      pagination: PaginationRequest(page: pageToRequest, limit: 50),
      bookingFilter: BookingFilter(
        bookingStatusId: _bookingStatusId,
        branchId: _branchId,
        roomTypeId: _roomTypeId,
        bookingSource: _bookingSource,
        paymentStatus: _paymentStatus,
        stayDuration: _stayDuration,
        reportType: _reportType,
        fromDate: _fromDate,
        toDate: _toDate,
        arrivalDateFilter: _arrivalDateFilter,
        departureDateFilter: _departureDateFilter,
      ),
    );
print(request.toJson());
    final requestKey = json.encode(request.toJson());

    if (!loadMore && requestKey != _lastRequestKey) {
      _arrivalReports.clear();
      _stayOverReports.clear();
      _arrivalPagination = null;
      _stayOverPagination = null;
      _page = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = "${BaseUrl.apiUrl}Booking/ArrivalReport";
      final headers = {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      };
      final requestBody = json.encode(request.toJson());

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);

        if (body.containsKey('arrivalReport')) {
          final data = ArrivalStayResponse.fromJson(body);

          _arrivalPagination = data.arrivalReport.pagination;
          if (loadMore) {
            _arrivalReports.addAll(data.arrivalReport.arrivalReport);
          } else {
            _arrivalReports = data.arrivalReport.arrivalReport;
          }

          _stayOverPagination = data.stayOver.pagination;
          if (loadMore) {
            _stayOverReports.addAll(data.stayOver.stayOver);
          } else {
            _stayOverReports = data.stayOver.stayOver;
          }

          _page++;
          _lastRequestKey = requestKey;
        } else {
          _errorMessage = body['message'] ?? "Invalid response format";
        }
      } else {
        try {
          final errorBody = json.decode(response.body);
          _errorMessage =
              errorBody['message'] ?? "Status ${response.statusCode}";
        } catch (e) {
          _errorMessage = "Request failed with status ${response.statusCode}";
        }
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _arrivalReports.clear();
    _stayOverReports.clear();
    _arrivalPagination = null;
    _stayOverPagination = null;
    _page = 1;
    _errorMessage = null;
    _lastRequestKey = null;
    notifyListeners();
  }
}
