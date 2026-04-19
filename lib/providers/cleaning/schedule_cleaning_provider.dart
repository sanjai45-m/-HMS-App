import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../../models/cleaning/schedule_cleaning_model.dart';
import '../login/refresh_token_provider.dart';

class ScheduleCleaningProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> scheduleCleaning({
    required int roomId,
    required int cleaningStatusId,
    required DateTime scheduleDate,
    required String specialInstructions,
    required int reportedBy,
    bool isMaintance = true,
  }) async {
    try {
      print("Step 1: Starting scheduleCleaning function.");
      final tokenService = TokenService();
      print("Step 2: Checking token validity.");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        print(
          "Step 2.1: Token is invalid. Setting error message: $_errorMessage",
        );
        notifyListeners();
        return false;
      }

      print("Step 2.2: Token is valid.");
      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();
      print("Step 3: Set loading state to true and cleared previous messages.");

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Room/ScheduleCleaningAndMaintance",
      );
      print("Step 4: API URL created: $url");

      final request = ScheduleCleaningRequest(
        roomId: roomId,
        cleaningStatusId: cleaningStatusId,
        scheduleDate: scheduleDate,
        specialInstructions: specialInstructions,
        reportedBy: reportedBy,
        isMaintance: isMaintance,
      );
      print("Step 5: Created request object: ${request.toJson()}");

      print("Step 6: Making HTTP POST request.");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );
      print(
        "Step 7: Received response with status code: ${response.statusCode}",
      );
      print("Step 7.1: Response body: ${response.body}");

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        print("Step 8: Response status is 200 (Success).");
        // For your API, 200 status means success regardless of the response body
        if (body is Map<String, dynamic> && body.containsKey('message')) {
          _successMessage = body['message'] as String;
        } else {
          _successMessage = "Operation completed successfully.";
        }
        print("Step 8.1: Setting success message: $_successMessage");
        return true;
      } else {
        print("Step 9: Response status is not 200 (Error).");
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
        print("Step 9.1: Setting error message: $_errorMessage");
        return false;
      }
    } catch (e) {
      print("Step 10: An exception occurred: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("Step 10.1: Setting error message from exception: $_errorMessage");
      return false;
    } finally {
      _isLoading = false;
      print(
        "Step 11 (finally): Set loading state to false and notifying listeners.",
      );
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
