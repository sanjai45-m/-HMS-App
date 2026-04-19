import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/housekeeping/mark_complete_model.dart';
import '../login/refresh_token_provider.dart';

class MarkCompleteProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> markAsComplete(String houseKeepingAndMaintanceId) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Room/MarkComplete?HouseKeepingAndMaintanceId=$houseKeepingAndMaintanceId",
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final markCompleteModel = MarkCompleteModel.fromJson(body);
        _successMessage = markCompleteModel.message;
        Future.delayed(const Duration(seconds: 2), () {
          _successMessage = null;
          notifyListeners();
        });

        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to mark task as complete.";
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

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}