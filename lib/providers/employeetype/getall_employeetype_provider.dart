import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/Employeetype/get_employee_type_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllEmployeeTypeProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<EmployeeType> _employeeTypes = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<EmployeeType> get employeeTypes => _employeeTypes;

  Future<bool> fetchAllEmployeeTypes() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}EmployeeType/GetAllEmployeeType");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic>? empTypeListRaw =
        (body is Map<String, dynamic> && body['employeeType'] != null)
            ? body['employeeType'] as List<dynamic>
            : null;

        if (empTypeListRaw != null) {
          _employeeTypes = empTypeListRaw
              .map((e) => EmployeeType.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _employeeTypes = [];
        }
        return true;
      } else {
        _errorMessage = (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch employee types.";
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

  void clearData() {
    _employeeTypes = [];
    _errorMessage = null;
    notifyListeners();
  }
}
