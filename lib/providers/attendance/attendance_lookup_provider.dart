import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/attendance/attendance_lookup_model.dart';
import '../login/refresh_token_provider.dart';

class AttendanceLookupProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<AttendanceLookup> _attendanceLookups = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<AttendanceLookup> get attendanceLookups => _attendanceLookups;

  /// Fetch all attendance lookups
  Future<bool> fetchAttendanceLookups() async {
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

      final url = Uri.parse(
        "${BaseUrl.apiUrl}AttendanceAndPayRoll/GetAttendanceLookUp",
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
        _attendanceLookups = AttendanceLookupResponse.fromJson(
          body,
        ).attendanceLookUps;
        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to fetch attendance lookups.";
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

  // Get lookup by name
  AttendanceLookup? getLookupByName(String name) {
    return _attendanceLookups.firstWhere(
      (lookup) => lookup.name.toLowerCase() == name.toLowerCase(),
      orElse: () => AttendanceLookup(id: 0, name: ''),
    );
  }

  // Get lookup by short code
  AttendanceLookup? getLookupByShortCode(String shortCode) {
    for (var lookup in _attendanceLookups) {
      if (lookup.shortCode == shortCode.toUpperCase()) {
        return lookup;
      }
    }
    return null;
  }

  void clearData() {
    _attendanceLookups = [];
    _errorMessage = null;
    notifyListeners();
  }
}
