// providers/measurement/measurement_provider.dart
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/measurement/measurement_model.dart';
import '../login/refresh_token_provider.dart';

class MeasurementProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<Measurement> _measurements = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<Measurement> get measurements => _measurements;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess(String? msg) {
    _successMessage = msg;
    notifyListeners();
  }

  Future<bool> fetchAllMeasurements() async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        _setLoading(false);
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final uri = Uri.parse("${BaseUrl.apiUrl}Measurement/getallMeasurement");

      final response = await http.get(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      print('Measurement API Response Status: ${response.statusCode}');
      print('Measurement API Response Body: ${response.body}');

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body is Map<String, dynamic>) {
          final measurementModel = MeasurementListModel.fromJson(body);
          _measurements = measurementModel.data;
          _setSuccess('Measurements fetched successfully.');
          print('Successfully fetched ${_measurements.length} measurements');
        } else {
          _measurements = [];
          _setSuccess('No measurements found.');
        }
        return true;
      } else {
        _setError(
          body is Map
              ? (body['message'] ?? ErrorUtils.extractErrorMessage(body))
              : ErrorUtils.extractErrorMessage(response),
        );
        return false;
      }
    } catch (e) {
      final errorMsg = ErrorUtils.extractErrorMessage(e);
      print('Measurement API Exception: $errorMsg');
      _setError(errorMsg);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Clear cached measurements & messages
  void clear() {
    _measurements.clear();
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Reset only messages (keeps cached measurements)
  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
