import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/bookings_report_request_model.dart';
import '../login/refresh_token_provider.dart';

class BookingsBytesReportProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  Uint8List? _pdfBytes;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Uint8List? get pdfBytes => _pdfBytes;
  int _page = 1;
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

  Future<Uint8List?> fetchBookingBytesReportPdf() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return null;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final request = BookingsReportRequestModel(
        page: 1,
        limit: 30,
        bookingStatusId: _bookingStatusId,
        branchId: _branchId,
        roomTypeId: _roomTypeId,
        stayDuration: _stayDuration,
        bookingSource: _bookingSource,
        paymentStatus: _paymentStatus,
        fromDate: _fromDate,
        toDate: _toDate,
        reportType: _reportType!,
        arrivalDateFilter: _arrivalDateFilter,
        departureDateFilter: _departureDateFilter,
      );
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Booking/GetBookingPdf");
      print(request.toJson());

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );
      debugPrint(response.headers['content-type']);
      if (response.statusCode == 200) {
        _pdfBytes = response.bodyBytes;
        notifyListeners();
        return response.bodyBytes;
      } else {
        _errorMessage = "Failed to fetch Booking PDF";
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
