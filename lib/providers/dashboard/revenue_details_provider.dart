import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/dashboard/revenue_details_model.dart';
import '../login/refresh_token_provider.dart';

class RevenueDetailsProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<RevenueDetailsModel> _revenueDetails = [];
  String _selectedType = 'Revenue';
  DateTime? _fromDate;
  DateTime? _toDate;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RevenueDetailsModel> get revenueDetails => _revenueDetails;
  String get selectedType => _selectedType;
  DateTime? get fromDate => _fromDate;
  DateTime? get toDate => _toDate;

  List<RevenueDetailsModel> get filteredRevenueDetails {
    return _revenueDetails.where((item) {
      switch (_selectedType.toLowerCase()) {
        case 'revenue':
          return true;
        case 'pending':
          return item.pendingAmount > 0;
        case 'collected':
          return item.paidAmount > 0;
        default:
          return true;
      }
    }).toList();
  }

  double get totalGrandTotal {
    return filteredRevenueDetails.fold(
      0.0,
      (sum, item) => sum + item.grandTotal,
    );
  }

  double get totalPaidAmount {
    return filteredRevenueDetails.fold(
      0.0,
      (sum, item) => sum + item.paidAmount,
    );
  }

  double get totalPendingAmount {
    return filteredRevenueDetails.fold(
      0.0,
      (sum, item) => sum + item.pendingAmount,
    );
  }

  int get totalBookings => filteredRevenueDetails.length;
  int get totalRooms {
    return filteredRevenueDetails.fold(
      0,
      (sum, item) => sum + item.totalNoOfRooms,
    );
  }

  Future<bool> fetchRevenueDetails({
    required DateTime fromDate,
    required DateTime toDate,
    required String type,
    String? source,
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
      _selectedType = type;
      _fromDate = fromDate;
      _toDate = toDate;
      notifyListeners();

      final Map<String, String> queryParams = {
        'fromDate': _formatDateForApi(fromDate),
        'ToDate': _formatDateForApi(toDate),
        'type': type,
      };

      if (source != null && source.trim().isNotEmpty) {
        queryParams['source'] = source;
      }

      final uri = Uri.parse("${BaseUrl.apiUrl}Dashboard/GetRevenueDetails")
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        if (body is Map && body.containsKey('data')) {
          final List<dynamic> data = body['data'];

          _revenueDetails =
              data.map((item) => RevenueDetailsModel.fromJson(item)).toList();

          notifyListeners();
          return true;
        } else {
          _errorMessage = "Invalid response format";
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage =
        "Failed to fetch revenue details. Status: ${response.statusCode}";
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


  String _formatDateForApi(DateTime date) {
    final year = date.year;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  void updateSelectedType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  void updateDateRange(DateTime fromDate, DateTime toDate) {
    _fromDate = fromDate;
    _toDate = toDate;
    notifyListeners();
  }

  void clearData() {
    _revenueDetails.clear();
    _selectedType = 'Revenue';
    _fromDate = null;
    _toDate = null;
    notifyListeners();
  }

  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }

  List<RevenueDetailsModel> searchRevenueDetails(String query) {
    if (query.isEmpty) return filteredRevenueDetails;

    final lowercaseQuery = query.toLowerCase();
    return filteredRevenueDetails.where((item) {
      return item.customerName.toLowerCase().contains(lowercaseQuery) ||
          item.bookingCode.toLowerCase().contains(lowercaseQuery) ||
          item.bookingSource.toLowerCase().contains(lowercaseQuery) ||
          item.phoneNumber.contains(query);
    }).toList();
  }

  Map<String, List<RevenueDetailsModel>> groupByCheckinDate(
    List<RevenueDetailsModel> bookings,
  ) {
    final Map<String, List<RevenueDetailsModel>> grouped = {};

    for (final booking in bookings) {
      final dateKey = _formatDate(booking.checkinDate);
      grouped.putIfAbsent(dateKey, () => []).add(booking);
    }

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final dateA = DateTime.parse(a.value.first.checkinDate.toString());
        final dateB = DateTime.parse(b.value.first.checkinDate.toString());
        return dateB.compareTo(dateA);
      });

    return Map.fromEntries(sortedEntries);
  }

  String _formatDate(DateTime date) {
    final months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }
}
