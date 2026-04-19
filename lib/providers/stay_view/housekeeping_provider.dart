import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../core/utils/constant.dart';
import '../../models/stay_view/housekeeping_model.dart';
import '../login/refresh_token_provider.dart';

class HousekeepingApiProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  HousekeepingDetail? _housekeepingDetail;
  int? _currentRoomId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  HousekeepingDetail? get housekeepingDetail => _housekeepingDetail;
  int? get currentRoomId => _currentRoomId;

  Future<bool> fetchHousekeepingDetails(int roomId) async {
    if (_isLoading) return false;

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
      _currentRoomId = roomId;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Room/GetAllHouseKeepingAndMaintance?RoomId=$roomId",
      );

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final responseModel = HousekeepingApiResponse.fromJson(body);

        if (responseModel.data.isNotEmpty) {
          _housekeepingDetail = responseModel.data.first;
        } else {
          _housekeepingDetail = null;
        }

        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to fetch housekeeping details. Status: ${response.statusCode}";
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearData() {
    _housekeepingDetail = null;
    _currentRoomId = null;
    _errorMessage = null;
    notifyListeners();
  }

  // Helper methods to get formatted data for UI
  String getCleaningStatus() {
    if (_housekeepingDetail == null) return 'Unknown';

    final status = _housekeepingDetail!.cleaningStatus.toLowerCase();
    if (status.contains('dirty')) {
      return 'Needs Cleaning';
    } else if (status.contains('clean')) {
      return 'Clean';
    } else if (status.contains('maintenance')) {
      return 'Maintenance';
    }
    return _housekeepingDetail!.cleaningStatus;
  }

  String getNextCleaning() {
    if (_housekeepingDetail == null) return 'N/A';

    final status = _housekeepingDetail!.cleaningStatus.toLowerCase();
    if (status.contains('dirty') || status.contains('maintenance')) {
      return 'As soon as possible';
    }
    // You can add logic based on schedule date if needed
    return 'When requested';
  }

  String getFormattedLastCleanedDate() {
    if (_housekeepingDetail == null) return 'N/A';

    try {
      return DateFormat(
        'MMM dd, yyyy, hh:mm a',
      ).format(_housekeepingDetail!.lastCleanedDate);
    } catch (e) {
      return 'Invalid date';
    }
  }

  String getFormattedScheduleDate() {
    if (_housekeepingDetail == null) return 'N/A';

    try {
      return DateFormat(
        'MMM dd, yyyy, hh:mm a',
      ).format(_housekeepingDetail!.scheduleDate);
    } catch (e) {
      return 'Invalid date';
    }
  }

  Color getStatusColor() {
    if (_housekeepingDetail == null) return Colors.black87;

    final status = _housekeepingDetail!.cleaningStatus.toLowerCase();
    if (status.contains('clean')) return const Color(0xFF34AA65);
    if (status.contains('dirty')) return const Color(0xFFE53636);
    if (status.contains('maintenance')) return const Color(0xFFFFA500);
    return Colors.black87;
  }
}
