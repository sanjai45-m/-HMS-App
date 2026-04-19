import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/dashboard/room_type_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class RoomTypePerformanceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  RoomPerformanceResponse? _roomPerformanceData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RoomPerformanceResponse? get roomPerformanceData => _roomPerformanceData;
  List<RoomTypePerformance> get roomTypePerformanceList =>
      _roomPerformanceData?.details.roomTypePerformance ?? [];

  double get overallPercentage => _roomPerformanceData?.details.all ?? 0.0;

  String _toLocalIso8601(DateTime dt) {
    return '${dt.year}-${_twoDigits(dt.month)}-${_twoDigits(dt.day)}'
        'T${_twoDigits(dt.hour)}:${_twoDigits(dt.minute)}:${_twoDigits(dt.second)}.000';
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');


  Future<bool> fetchRoomTypePerformance({
    required DateTime fromDate,
    required DateTime toDate,
    required BuildContext context,
  }) async {
    print("Step 1: Starting fetchRoomTypePerformance...");
    try {
      print(
        "Step 2: Creating TokenService instance and ensuring token is valid.",
      );
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        print("Step 2.1: Token is not valid or session expired.");
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      print(
        "Step 3: Setting loading state to true and clearing previous errors.",
      );
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
        context,
        listen: false,
      );
      final branchId = selectedBranchProvider.selectedBranchId ?? "1";


      // Format dates to ISO string as required by API
      print("Step 4: Formatting dates for the API request.");
      final frdate = fromDate.toIso8601String();
      final todate = toDate.toIso8601String();
      print(" - fromDate (UTC): $frdate");
      print(" - toDate (UTC): $todate");

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Dashboard/RoomTypePerformance",
      ).replace(queryParameters: {
        'frdate': frdate,
        'todate': todate,
        'BranchId': branchId,
      });
      print("Step 5: Making HTTP GET request to URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );
      print(
        "Step 6: Received response with status code: ${response.statusCode}",
      );
      print(" - Response Body: ${response.body}");

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        print("Step 7: Response is successful (200). Parsing response body.");
        // Check if the response body is a Map (single object)
        if (body is Map<String, dynamic>) {
          print(
            " - Response body is a Map. Attempting to parse with RoomPerformanceResponse.fromJson.",
          );
          _roomPerformanceData = RoomPerformanceResponse.fromJson(body);
        }
        // Check if the response has a 'data' key containing the performance data
        else if (body is Map<String, dynamic> && body.containsKey('data')) {
          print(
            " - Response body contains a 'data' key. Parsing the 'data' object.",
          );
          final dynamic data = body['data'];
          if (data is Map<String, dynamic>) {
            _roomPerformanceData = RoomPerformanceResponse.fromJson(data);
          } else {
            print("   - Error: 'data' key does not contain a valid Map.");
            _errorMessage = "Unexpected data format in response";
            return false;
          }
        }
        // Handle case where response might be the details directly
        else if (body is Map<String, dynamic> &&
            (body.containsKey('all') ||
                body.containsKey('roomTypePerformance'))) {
          _roomPerformanceData = RoomPerformanceResponse(
            details: RoomPerformanceDetails.fromJson(body),
          );
          print(
            " - Response body seems to be the details directly. Wrapping it in RoomPerformanceResponse.",
          );
        } else {
          print(" - Error: Unexpected response format.");
          _errorMessage = "Unexpected response format";
          return false;
        }

        print("Step 8: Data parsed successfully. Notifying listeners.");
        print(" - Success Response: ${_roomPerformanceData?.toJson()}");
        notifyListeners();
        print(
          "Step 9: fetchRoomTypePerformance completed successfully, returning true.",
        );

        return true;
      } else {
        print(
          "Step 7.1: Response failed with status code ${response.statusCode}.",
        );
        _errorMessage =
            (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch room type performance data.";
        print(" - Error Message: $_errorMessage");
        print(
          "Step 9: fetchRoomTypePerformance completed with an error, returning false.",
        );
        return false;
      }
    } catch (e) {
      print("Step X: An exception occurred in the try block.");
      print(" - Exception: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print(
        "Step 9: fetchRoomTypePerformance completed with an exception, returning false.",
      );
      return false;
    } finally {
      print(
        "Step 10: Executing finally block. Setting loading state to false.",
      );
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear all data
  void clearData() {
    _roomPerformanceData = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Get performance for a specific room type
  RoomTypePerformance? getPerformanceForRoomType(int roomTypeId) {
    return roomTypePerformanceList.firstWhere(
      (performance) => performance.roomTypeId == roomTypeId,
      orElse: () => RoomTypePerformance(
        roomTypeId: -1,
        roomTypeName: '',
        bookingCount: 0,
        percentage: 0.0,
      ),
    );
  }

  /// Get top performing room type
  RoomTypePerformance? get topPerformingRoomType {
    if (roomTypePerformanceList.isEmpty) return null;
    return roomTypePerformanceList.reduce(
      (a, b) => a.percentage > b.percentage ? a : b,
    );
  }

  /// Get total booking count across all room types
  int get totalBookingCount {
    return roomTypePerformanceList.fold(
      0,
      (sum, performance) => sum + performance.bookingCount,
    );
  }
}
