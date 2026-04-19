import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/attendance/attendance_lookup_model.dart';
import '../../models/attendance/attendance_model.dart';
import '../../models/attendance/attendance_request_model.dart';
import '../../views/salary_staff/staff_attentance_ui.dart';
import '../login/refresh_token_provider.dart';

class AttendanceProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _saveMessage;
  AttendanceResponse? _attendanceData;
  DateTime _selectedDate = DateTime.now();
  List<AttendanceLookup> _attendanceLookups = [];

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get saveMessage => _saveMessage;
  AttendanceResponse? get attendanceData => _attendanceData;
  DateTime get selectedDate => _selectedDate;
  List<AttendanceLookup> get attendanceLookups => _attendanceLookups;
  int? _savingEmployeeId; // Track which employee is being saved
  int? get savingEmployeeId => _savingEmployeeId;
  int? getSavingEmployeeId() => _savingEmployeeId;

  List<Employee> get employees {
    if (_attendanceData == null) return [];
    return _attendanceData!.employeesAttendances
        .map((attendance) => attendance.toEmployee())
        .toList();
  }

  /// Fetch attendance data by date
  Future<bool> fetchAttendanceByDate(DateTime date) async {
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
      _selectedDate = date;
      notifyListeners();

      final formattedDate = DateFormat('yyyy-MM-dd').format(date);
      final url = Uri.parse(
        "${BaseUrl.apiUrl}AttendanceAndPayRoll/GetByDate?date=$formattedDate",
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
        _attendanceData = AttendanceResponse.fromJson(body);
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch attendance data.";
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

  /// Fetch attendance lookups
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

  Future<bool> saveAttendance({
    required int employeeId,
    required String employeeName,
    required int lookUpId,
    required DateTime date,
    int? attendanceId,
    String? inTime,
    String? outTime,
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

      _isSaving = true;
      _savingEmployeeId = employeeId; // Track which employee is being saved
      _errorMessage = null;
      _saveMessage = null;
      notifyListeners();

      final formattedDate = DateFormat('yyyy-MM-dd').format(date);

      // Format current time for inTime/outTime if needed
      final now = DateTime.now();
      final formattedTime = DateFormat(
        "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'",
      ).format(now);

      final request = AttendanceRequest(
        date: formattedDate,
        employeeId: employeeId,
        lookUpId: lookUpId,
        attendanceId: attendanceId,
        inTime: inTime ?? formattedTime,
        outTime: outTime ?? formattedTime,
      );

      final url = Uri.parse(
        "${BaseUrl.apiUrl}AttendanceAndPayRoll/CreateOrUpdate",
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
        _saveMessage = body['message'] ?? "Attendance saved successfully.";

        await fetchAttendanceByDate(date);

        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to save attendance.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isSaving = false;
      _savingEmployeeId = null;
      notifyListeners();
    }
  }

  AttendanceLookup? getLookupByShortCode(String shortCode) {
    for (var lookup in _attendanceLookups) {
      if (lookup.shortCode == shortCode.toUpperCase()) {
        return lookup;
      }
    }
    return null;
  }

  AttendanceLookup? getLookupByName(String name) {
    try {
      return _attendanceLookups.firstWhere(
        (lookup) => lookup.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  int? getAttendanceIdForEmployee(int employeeId, DateTime date) {
    if (_attendanceData == null) return null;

    final attendance = _attendanceData!.employeesAttendances.firstWhere(
      (att) =>
          att.employeeId == employeeId &&
          att.date == DateFormat('yyyy-MM-dd').format(date),
      orElse: () => EmployeeAttendance(
        employeeId: 0,
        employeeName: '',
        employeeDept: '',
        date: '',
        lookUpName: '',
        createdBy: 0,
      ),
    );

    return attendance.attendanceId;
  }

  /// Update selected date and fetch data
  Future<void> updateSelectedDate(DateTime date) async {
    await fetchAttendanceByDate(date);
  }

  void clearData() {
    _attendanceData = null;
    _attendanceLookups = [];
    _errorMessage = null;
    _saveMessage = null;
    notifyListeners();
  }

  void clearSaveMessage() {
    _saveMessage = null;
    notifyListeners();
  }
}
