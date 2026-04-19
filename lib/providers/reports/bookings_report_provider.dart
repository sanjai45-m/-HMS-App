import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/bookings_report_model.dart';
import '../../models/reports_model/bookings_report_request_model.dart';
import '../login/refresh_token_provider.dart';

class BookingsReportProvider with ChangeNotifier {
  List<BookingsReportModelItem> _bookings = [];
  BookingsReportModelPagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;
  String? _lastRequestKey;

  int? _bookingStatusId;
  int? _branchId;
  int? _roomTypeId;
  int? _stayDuration;
  String? _bookingSource;
  String? _paymentStatus;
  String? _fromDate;
  String? _toDate;
  String? _reportType;
  DateRangeFilter? _arrivalDateFilter;
  DateRangeFilter? _departureDateFilter;

  List<BookingsReportModelItem> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore =>
      _pagination != null && _page <= (_pagination?.totalPages ?? 0);
  BookingsReportModelPagination? get pagination => _pagination;

  void setFilters({
    int? bookingStatusId,
    int? branchId,
    int? roomTypeId,
    int? stayDuration,
    String? bookingSource,
    String? fromDate,
    String? toDate,
    String? paymentStatus,
    required String reportType,
    DateRangeFilter? arrivalDateFilter,
    DateRangeFilter? departureDateFilter,
  }) {
    _bookingStatusId = bookingStatusId;
    _branchId = branchId;
    _roomTypeId = roomTypeId;
    _stayDuration = stayDuration;
    _bookingSource = bookingSource;
    _fromDate = fromDate;
    _toDate = toDate;
    _paymentStatus = paymentStatus;
    _reportType = reportType;
    _arrivalDateFilter = arrivalDateFilter;
    _departureDateFilter = departureDateFilter;
    notifyListeners();
  }

  Future<void> fetchBookingsReport({bool loadMore = false}) async {
    if (_isLoading) return;

    final tokenService = TokenService();
    if (!await tokenService.ensureValidAccessToken()) {
      _errorMessage = "Invalid or expired token";
      notifyListeners();
      return;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    final pageToRequest = loadMore ? _page : 1;

    final request = BookingsReportRequestModel(
      page: pageToRequest,
      limit: 50,
      bookingStatusId: _bookingStatusId,
      branchId: _branchId,
      stayDuration: _stayDuration,
      bookingSource: _bookingSource,
      paymentStatus: _paymentStatus,
      fromDate: _fromDate,
      toDate: _toDate,
      reportType: _reportType!,
      arrivalDateFilter: _arrivalDateFilter,
      departureDateFilter: _departureDateFilter,
    );
    print("The payload of inhouse guest is ${request.toJson()}");

    final requestKey = json.encode(request.toJson());

    if (!loadMore && requestKey != _lastRequestKey) {
      _bookings.clear();
      _pagination = null;
      _page = 1;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print("boooking ${request.toJson()}");
      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Booking/GetBookingReport"),
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final data = BookingsReportModelData.fromJson(body['data']);
        _pagination = data.pagination;

        if (loadMore) {
          _bookings.addAll(data.roomMaps);
        } else {
          _bookings = data.roomMaps;
        }

        _page++;
        _lastRequestKey = requestKey;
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
