import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/employee/create_employee_model.dart';
import '../login/refresh_token_provider.dart';

class CreateEmployeeProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;


  Future<bool> createEmployee(
      CreateEmployeeModel employee, {
        File? photo,
        List<File>? documentFiles,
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

      final uri = Uri.parse('${BaseUrl.apiUrl}Employee/CreateEmployee');

      final request = http.MultipartRequest("POST", uri);

      if (accessToken != null) {
        request.headers["Authorization"] = "Bearer $accessToken";
      }

      request.fields['BranchId'] = employee.branchId.toString();
      request.fields['DepartmentId'] = employee.departmentId.toString();
      request.fields['Designation'] = employee.designation;
      request.fields['EmployeeTypeId'] = employee.employeeTypeId.toString();
      request.fields['FirstName'] = employee.firstName;
      request.fields['LastName'] = employee.lastName;
      request.fields['Gender'] = employee.gender.toLowerCase();
      request.fields['MobileNumber'] = employee.mobileNumber;
      request.fields['OrganizationId'] = employee.organizationId.toString();
      request.fields['Email'] = employee.email;
      request.fields['BloodGroup'] = employee.bloodGroup;
      request.fields['SalaryType'] = employee.salaryType!;
      request.fields['Salary'] = employee.salary?.toString() ?? '';
      request.fields['IsActive'] = 'true';

      if (employee.joiningDate != null && employee.joiningDate!.isNotEmpty) {
        request.fields['JoiningDate'] = employee.joiningDate!;
      }

      String addressesJsonString = '[]';
      if (employee.addressesJson.isNotEmpty) {
        final addressesList = employee.addressesJson
            .map((addr) => addr.toJson())
            .toList();
        addressesJsonString = jsonEncode(addressesList);
      }
      request.fields['AddressesJson'] = addressesJsonString;

      String bankDetailsJsonString = '[]';
      if (employee.bankDetailsJson.isNotEmpty) {
        final bankDetailsList = employee.bankDetailsJson
            .map((bank) => bank.toJson())
            .toList();
        bankDetailsJsonString = jsonEncode(bankDetailsList);
      }
      request.fields['BankDetailsJson'] = bankDetailsJsonString;

      if (photo != null && photo.existsSync()) {
        final mimeType = lookupMimeType(photo.path);
        final contentType = mimeType != null
            ? MediaType.parse(mimeType)
            : MediaType('application', 'octet-stream');
        request.files.add(
          await http.MultipartFile.fromPath(
            "Photo",
            photo.path,
            contentType: contentType,
          ),
        );
      }

      if (documentFiles != null) {
        for (final file in documentFiles) {
          if (!file.existsSync()) continue;
          final mimeType = lookupMimeType(file.path);
          final contentType = mimeType != null
              ? MediaType.parse(mimeType)
              : MediaType('application', 'octet-stream');
          request.files.add(
            await http.MultipartFile.fromPath(
              "Documents",
              file.path,
              contentType: contentType,
            ),
          );
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      Map<String, dynamic>? body;
      if (response.body.isNotEmpty) {
        try {
          body = json.decode(response.body) as Map<String, dynamic>?;
        } catch (e) {
          body = null;
          print("Failed to parse response body: $e");
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage = (body?['message'] is String)
            ? body!['message']
            : "Employee created successfully.";
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = (body?['message'] is String)
            ? body!['message']
            : "Failed to create employee. Status: ${response.statusCode}. Response: ${response.body}";
        _successMessage = null;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print("Exception during createEmployee: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      print("createEmployee finished");
    }
  }
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}