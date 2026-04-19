import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/booking_status_model.dart';
import '../login/refresh_token_provider.dart';

class NoShowBookingProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<BookingStatus> _bookingStatuses = [];
  BookingStatus? _noShowStatus;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<BookingStatus> get bookingStatuses => _bookingStatuses;
  BookingStatus? get noShowStatus => _noShowStatus;

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    _bookingStatuses = [];
    _noShowStatus = null;
    notifyListeners();
  }

  Future<bool> fetchBookingStatuses() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/GetAllBookingStatus");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : {};

      if (response.statusCode == 200) {
        final statusResponse = BookingStatusResponse.fromJson(body);
        _bookingStatuses = statusResponse.bookingStatuses;

        _noShowStatus = _bookingStatuses.firstWhere(
          (status) => status.statusName.toLowerCase() == 'noshow',
          orElse: () => BookingStatus(
            bookingStatusId: 4,
            statusName: 'NoShow',
            status: true,
          ),
        );

        return true;
      } else {
        _errorMessage = body['message'] ?? 'Failed to fetch booking statuses.';
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<String> getStatusNames() {
    return _bookingStatuses.map((status) => status.statusName).toList();
  }

  BookingStatus? getStatusByName(String statusName) {
    try {
      return _bookingStatuses.firstWhere(
        (status) => status.statusName.toLowerCase() == statusName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> markAsNoShow({
    required List<int> bookingIds,
    required String reason,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      if (_noShowStatus == null) {
        final statusFetched = await fetchBookingStatuses();
        if (!statusFetched) {
          _errorMessage = 'Failed to fetch booking statuses.';
          notifyListeners();
          return false;
        }
      } else {}

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/UpdateRoomBookingStatus");

      final request = UpdateBookingStatusRequest(
        bookingRoomMapIds: bookingIds,
        bookingStatusId: _noShowStatus!.bookingStatusId,
      );

      final requestBody = json.encode(request.toJson());

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : {};

      if (response.statusCode == 200 ) {
        _successMessage = body['message'] ?? 'Booking marked as No Show successfully.';
        return true;
      } else {
        _errorMessage = body['message'] ?? 'Failed to mark booking as No Show.';
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  int getNoShowStatusId() {
    return _noShowStatus?.bookingStatusId ?? 4;
  }
}
