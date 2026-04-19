import 'dart:convert';
import 'dart:math';
import 'dart:developer'as developer;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/new_getall_booking_request_model.dart';
import '../../models/booking/new_getall_booking_response_model.dart';
import '../login/refresh_token_provider.dart';

class RoomSeparatedBookingProvider with ChangeNotifier {
  List<NewBookingRoomMapItem> _bookings = [];
  NewBookingPagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;

  String? _orderBy;
  String? _order;
  String? _lastRequestKey;

  int? _customerId;
  int? _agentId;
  bool? _onlyCheckedIn;
  List<int>? _bookingStatusId;
  String? _arrivalDate;
  String? _departureDate;
  int? _branchId;
  bool? _status;
  bool? _getAll;

  List<NewBookingRoomMapItem> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasMore =>
      _pagination != null && _page <= (_pagination?.totalPages ?? 0);
  NewBookingPagination? get pagination => _pagination;
  void setSorting(String orderBy, String order) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void setFilters({
    int? customerId,
    bool? onlyCheckedIn,
    List<int>? bookingStatusId,
    String? arrivalDate,
    String? departureDate,
    int? branchId,
    bool? status,
    bool? getAll,
  }) {
    _customerId = customerId;
    _onlyCheckedIn = onlyCheckedIn;
    _bookingStatusId = bookingStatusId;
    _arrivalDate = arrivalDate;
    _departureDate = departureDate;
    _branchId = branchId;
    _status = status;
    _getAll = getAll;
    notifyListeners();
  }

  void reset() {
    _bookings.clear();
    _page = 1;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchBookings({bool loadMore = false}) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');
    if (_isLoading) return;

    final int pageToRequest = loadMore ? _page : 1;

    final requestObj = RoomSeparatedBookingRequest(
      page: pageToRequest,
      limit: 50,
      customerId: _customerId,
      agentId: _agentId,
      onlyCheckedIn: _onlyCheckedIn,
      bookingStatusId: _bookingStatusId,
      arrivalDate: _arrivalDate,
      departureDate: _departureDate,
      branchId: _branchId,
      orderBy: _orderBy,
      order: _order,
      status: _status,
      getAll: _getAll,
    );

    final String currentRequestKey = json.encode(requestObj.toJson());

    developer.log(
      'fetchBookings request: ${requestObj.toJson()}',
    );


    if (!loadMore) {
      if (_lastRequestKey == null || _lastRequestKey != currentRequestKey) {
        _bookings.clear();
        _pagination = null;
      }
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse("${BaseUrl.apiUrl}Booking/GetRoomSepareated");
      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(requestObj.toJson()),
      );

      final responseBody = json.decode(response.body);
    developer.log(
        'fetchBookings response status: ${response.statusCode} body: ${responseBody.toString()}',
      );

      if (response.statusCode == 200) {
        final result = NewBookingRoomMapData.fromJson(responseBody['data']);
        _pagination = result.pagination;

        if (result.roomMaps.isNotEmpty) {
          if (loadMore) {
            _bookings.addAll(result.roomMaps);
            _page = pageToRequest + 1;
          } else {
            _bookings = result.roomMaps;
            _page = pageToRequest + 1;
          }
        } else {
          if (!loadMore) {
            _bookings = [];
            _page = 1;
          }
        }
        _lastRequestKey = currentRequestKey;
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch bookings.";
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
