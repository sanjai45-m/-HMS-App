// providers/cleaning/schedule_cleaning_provider.dart (simplified)
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../../models/cleaning/schedule_cleaning_model.dart';
import '../login/refresh_token_provider.dart';

class ScheduleCleaning2 with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Schedule cleaning and maintenance for a room
  Future<bool> scheduleCleaning2({
    required int roomId,
    required int cleaningStatusId,
    required DateTime scheduleDate,
    required String specialInstructions,
    required int reportedBy,
    bool isMaintance = false,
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
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Room/ScheduleCleaningAndMaintance",
      );

      final request = ScheduleCleaningRequest(
        roomId: roomId,
        cleaningStatusId: cleaningStatusId,
        scheduleDate: scheduleDate,
        specialInstructions: specialInstructions,
        reportedBy: reportedBy,
        isMaintance: isMaintance,
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        // For your API, 200 status means success regardless of the response body
        if (body is Map<String, dynamic> && body.containsKey('message')) {
          _successMessage = body['message'] as String;
        } else {
          _successMessage = "Operation completed successfully.";
        }
        return true;
      } else {
        // Handle non-200 status codes
        if (body is Map<String, dynamic>) {
          _errorMessage =
              body['message'] ??
              body['error'] ??
              body['errorMessage'] ??
              "Failed to schedule cleaning. Status: ${response.statusCode}";
        } else {
          _errorMessage =
              "Failed to schedule cleaning. Status: ${response.statusCode}";
        }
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

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void resetState() {
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
