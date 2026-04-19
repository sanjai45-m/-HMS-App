// providers/booking/booking_provider.dart
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/booking_status_model.dart';
import '../../models/booking/get_all_booking_model.dart';
import '../login/refresh_token_provider.dart';

class BookingProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<Booking> _bookings = [];
  int? _selectedCustomerId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Booking> get bookings => _bookings;
  int? get selectedCustomerId => _selectedCustomerId;

  Future<bool> fetchAllBookings({required int customerId}) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _selectedCustomerId = customerId;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Booking/GetAllBookings?GetByCustomerId=true",
      );

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _bookings = BookingResponse.fromJson(body).bookings;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch bookings.";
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

  Future<bool> fetchAllBookingsWithoutFilter() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      print("Step 2: Checked token validity. Is token valid? $isTokenValid");

      if (!isTokenValid) {
        print(
          "Step 3: Token is not valid. Setting error message and returning false.",
        );
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      print("Step 4: Retrieved access token.");

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      print("Step 5: Set loading state to true and notified listeners.");

      String urlString =
          "${BaseUrl.apiUrl}Booking/GetAllBookings?GetByCustomerId=true";
      print("Step 6: Base URL is: $urlString");

      final url = Uri.parse(urlString);
      print("Step 8: Parsed the final URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );
      print("Step 9: Sent GET request to the server.");
      print(
        "Step 10: Received response with status code: ${response.statusCode}",
      );

      final body = json.decode(response.body);
      print("Step 11: Decoded response body.");

      if (response.statusCode == 200) {
        print("Step 12: Response status code is 200 (Success).");
        _bookings = BookingResponse.fromJson(body).bookings;
        print(
          "Step 13: Parsed bookings from response. Found ${_bookings.length} bookings.",
        );
        return true;
      } else {
        print(
          "Step 12: Response status code is not 200. It's ${response.statusCode}.",
        );
        _errorMessage = body['message'] ?? "Failed to fetch bookings.";
        print("Step 13: Set error message: $_errorMessage");
        return false;
      }
    } catch (e) {
      print("Step CATCH: An error occurred: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("Step CATCH: Set error message: $_errorMessage");
      return false;
    } finally {
      print("Step FINALLY: Executing finally block.");
      _isLoading = false;
      notifyListeners();
      print(
        "Step FINALLY: Set loading state to false and notified listeners. Fetch process finished.",
      );
    }
  }
  // Add these methods to your BookingProvider class

  /// Fetches bookings with filters
  Future<bool> fetchBookingsWithFilters({
    DateTime? arrivalDate,
    DateTime? departureDate,
    String? status,
    int? bookingStatusId,
    bool? onlyCheckedIn,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // Build URL with filters
      String urlString =
          "${BaseUrl.apiUrl}Booking/GetAllBookings?GetByCustomerId=false";

      // Add CustomerId if available (from your secure storage)
      final customerIdString = await tokenService.storage.read(key: 'user_id');
      if (customerIdString != null && customerIdString.isNotEmpty) {
        urlString += "&CustomerId=$customerIdString";
      }

      // Add arrival date filter
      if (arrivalDate != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(arrivalDate);
        urlString += "&ArrivalDate=$formattedDate";
      }

      // Add departure date filter
      if (departureDate != null) {
        final formattedDate = DateFormat('yyyy-MM-dd').format(departureDate);
        urlString += "&DepartureDate=$formattedDate";
      }

      // Add booking status ID filter
      if (bookingStatusId != null) {
        urlString += "&bookingStatusId=$bookingStatusId";
      }

      // Add only checked in filter
      if (onlyCheckedIn != null) {
        urlString += "&onlyCheckedIn=$onlyCheckedIn";
      }

      print("Filter URL: $urlString");
      final url = Uri.parse(urlString);

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _bookings = BookingResponse.fromJson(body).bookings;
        print("Filtered bookings count: ${_bookings.length}");
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch filtered bookings.";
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

  /// Helper method to get status ID from status name
  int? getStatusIdFromName(String statusName, List<BookingStatus> statuses) {
    try {
      final status = statuses.firstWhere(
        (s) => s.statusName.toLowerCase() == statusName.toLowerCase(),
      );
      return status.bookingStatusId;
    } catch (e) {
      print("Status '$statusName' not found in available statuses");
      return null;
    }
  }

  /// Get bookings by status
  List<Booking> getBookingsByStatus(String status) {
    return _bookings
        .where((booking) => booking.roomDetails.first.bookingStatus == status)
        .toList();
  }

  /// Get upcoming bookings (future check-in dates)
  List<Booking> getUpcomingBookings() {
    final now = DateTime.now();
    return _bookings.where((booking) {
      try {
        final checkInDate = booking.roomDetails.first.checkInDate;
        return checkInDate.isAfter(now);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  /// Get current bookings (checked in)
  List<Booking> getCurrentBookings() {
    return _bookings
        .where(
          (booking) => booking.roomDetails.first.bookingStatus == 'CheckedIn',
        )
        .toList();
  }

  /// Get completed bookings (checked out)
  List<Booking> getCompletedBookings() {
    return _bookings
        .where(
          (booking) => booking.roomDetails.first.bookingStatus == 'CheckedOut',
        )
        .toList();
  }

  void clearData() {
    _bookings = [];
    _errorMessage = null;
    _selectedCustomerId = null;
    notifyListeners();
  }
}
