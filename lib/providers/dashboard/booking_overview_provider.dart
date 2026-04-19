import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/booking_overview_model.dart';
import '../login/refresh_token_provider.dart';

class BookingOverviewProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  List<BookingOverviewModel> _bookingOverview = [];
  int _totalBookings = 0;
  int _totalRooms = 0;
  double _totalBookedAmount = 0.0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<BookingOverviewModel> get bookingOverview => _bookingOverview;
  int get totalBookings => _totalBookings;
  int get totalRooms => _totalRooms;
  double get totalBookedAmount => _totalBookedAmount;
  double _overallOccupancyPercentage = 0.0;
  double get overallOccupancyPercentage => _overallOccupancyPercentage;

  List<Map<String, dynamic>> get pieChartData {
    if (_bookingOverview.isEmpty || _totalBookings == 0) return [];

    final Map<String, Map<String, dynamic>> grouped = {};

    for (final item in _bookingOverview) {
      final key = item.source.toLowerCase().trim();

      if (grouped.containsKey(key)) {
        grouped[key]!['bookingCount'] += item.bookingCount;
        grouped[key]!['totalRoomCount'] += item.totalRoomCount;
        grouped[key]!['totalBookedAmount'] += item.totalBookedAmount;
      } else {
        grouped[key] = {
          'label': _capitalizeFirstLetter(item.source),
          'otaId': item.otaId,
          'bookingCount': item.bookingCount,
          'totalRoomCount': item.totalRoomCount,
          'totalBookedAmount': item.totalBookedAmount,
        };
      }
    }

    final List<Map<String, dynamic>> result = [];
    for (final entry in grouped.entries) {
      final percentage = (entry.value['bookingCount'] / _totalBookings) * 100;

      result.add({
        'label': entry.value['label'],
        'otaId': entry.value['otaId'],
        'value': percentage,
        'bookingCount': entry.value['bookingCount'],
        'totalRoomCount': entry.value['totalRoomCount'],
        'totalBookedAmount': entry.value['totalBookedAmount'] ?? 0.0,
      });
    }

    // Sort by bookingCount (descending) for better visualization
    result.sort(
      (a, b) => (b['bookingCount'] as int).compareTo(a['bookingCount'] as int),
    );

    // Assign colors
    final List<Color> palette = [
      const Color(0xFF05CD99),
      const Color(0xFF67C7FB),
      const Color(0xFF9B51E0),
      const Color(0xFFF2994A),
      const Color(0xFFEB5757),
      const Color(0xFF2D9CDB),
      const Color(0xFF27AE60),
      const Color(0xFFBB6BD9),
      const Color(0xFFF2C94C),
      const Color(0xFF6FCF97),
      const Color(0xFF56CCF2),
      const Color(0xFFBDBDBD),
    ];

    for (int i = 0; i < result.length; i++) {
      result[i]['color'] = palette[i % palette.length];
    }

    return result;
  }

  /// Alternative: Show raw data without grouping
  List<Map<String, dynamic>> get rawPieChartData {
    if (_bookingOverview.isEmpty) return [];

    final List<Map<String, dynamic>> result = [];

    for (final item in _bookingOverview) {
      final percentage = (item.bookingCount / _totalBookings) * 100;

      result.add({
        'label': _capitalizeFirstLetter(item.source),
        'otaId': item.otaId,
        'value': percentage,
        'bookingCount': item.bookingCount,
        'totalRoomCount': item.totalRoomCount,
        'totalBookedAmount': item.totalBookedAmount,
      });
    }

    // Sort by bookingCount (descending)
    result.sort(
      (a, b) => (b['bookingCount'] as int).compareTo(a['bookingCount'] as int),
    );

    // Assign colors
    final List<Color> palette = [
      const Color(0xFF05CD99),
      const Color(0xFF67C7FB),
      const Color(0xFF9B51E0),
      const Color(0xFFF2994A),
      const Color(0xFFEB5757),
      const Color(0xFF2D9CDB),
      const Color(0xFF27AE60),
      const Color(0xFFBB6BD9),
      const Color(0xFFF2C94C),
      const Color(0xFF6FCF97),
      const Color(0xFF56CCF2),
      const Color(0xFFBDBDBD),
    ];

    for (int i = 0; i < result.length; i++) {
      result[i]['color'] = palette[i % palette.length];
    }

    return result;
  }

  /// Capitalize source name
  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// ================================
  /// API CALL
  /// ================================
  Future<bool> getBookingOverview({
    required int branchId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please login again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _bookingOverview = [];
      _totalBookings = 0;
      _totalRooms = 0;
      _totalBookedAmount = 0.0;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Dashboard/GetBookingOverview"
        "?fromDate=$startDate&toDate=$endDate",
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        print(body);

        if (body is Map<String, dynamic> && body.containsKey('sources')) {
          final List<dynamic> sourcesData = body['sources'];

          _bookingOverview = sourcesData
              .map<BookingOverviewModel>(
                (json) => BookingOverviewModel.fromJson(json),
          ).toList();

          _totalBookings = _bookingOverview.fold(
            0,
                (sum, item) => sum + item.bookingCount,
          );

          _totalRooms = _bookingOverview.fold(
            0,
                (sum, item) => sum + item.totalRoomCount,
          );

          _totalBookedAmount = _bookingOverview.fold(
            0.0,
                (sum, item) => sum + item.totalBookedAmount,
          );

          _overallOccupancyPercentage =
              (body['overallOccupancyPercentage'] as num?)?.toDouble() ?? 0.0;

          notifyListeners();
          return true;
        }
        else {
          _errorMessage = "Unexpected data structure";
          notifyListeners();
          return false;
        }
      } else {
        final body = json.decode(response.body);
        _errorMessage = body['message'] ?? "Failed to fetch booking overview.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double get averageOccupancy {
    if (_bookingOverview.isEmpty) return 0.0;
    final total = _bookingOverview.fold(
      0.0,
      (sum, item) => sum + item.occupancyPercentage,
    );
    return total / _bookingOverview.length;
  }

  /// ================================
  /// HELPERS
  /// ================================
  void resetMessages() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearData() {
    _bookingOverview = [];
    _totalBookings = 0;
    _totalRooms = 0;
    _totalBookedAmount = 0.0; // Clear amount
    notifyListeners();
  }
}
