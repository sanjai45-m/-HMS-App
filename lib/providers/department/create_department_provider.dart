import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:hms_backoffice/models/department/update_department_model.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/department/create_department_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class CreateDepartmentProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String? get successMessage => _successMessage;

  /// Creates a new department
  Future<bool> createDepartment({
    required String departmentName,
    required String description,
    required int branchId,
    String? contactNumber,
    String? email,
    BuildContext? context,
  }) async {
    print("Step 1: Starting createDepartment...");
    try {
      final tokenService = TokenService();
      print("Step 2: Ensuring access token is valid...");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        print("Error: Token is not valid. $_errorMessage");
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      print("Step 3: State updated to loading.");
      notifyListeners();

      // Get branch ID from global provider if not provided
      int finalBranchId = branchId;
      if (context != null && finalBranchId == 0) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        final branchIdString = selectedBranchProvider.selectedBranchId;
        if (branchIdString != null && branchIdString.isNotEmpty) {
          finalBranchId = int.tryParse(branchIdString) ?? 0;
        }
      }

      if (finalBranchId == 0) {
        _errorMessage = 'Please select a branch.';
        print("Error: Branch ID is required.");
        _isLoading = false;
        notifyListeners();
        return false;
      }

      print("Step 4: Using branch ID: $finalBranchId");

      final url = Uri.parse("${BaseUrl.apiUrl}Department/CreateDepartment");
      print("Step 5: Making API call to URL: $url");

      final request = CreateDepartmentRequest(
        department: departmentName,
        description: description,
        branchId: finalBranchId,
        contactNumber: contactNumber,
        email: email,
      );

      print("Step 6: Request payload: ${request.toJson()}");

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

      final body = json.decode(response.body);
      print("Step 8: Decoded response body: $body");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final createResponse = CreateDepartmentResponse.fromJson(body);
        _successMessage = createResponse.message;
        print("Step 9: Successfully created department: $_successMessage");
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create department.";
        print("Error: API call failed with message: $_errorMessage");
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("Error: An exception occurred: $e");
      return false;
    } finally {
      _isLoading = false;
      print("Step 10: Finalizing create department, setting loading to false.");
      notifyListeners();
    }
  }

  Future<bool> updateDepartment({
    required int departmentId,
    required String departmentName,
    required String description,
    required int branchId,
    bool? status,
    required int contactNumber,
    String? email,
    BuildContext? context,
  }) async {
    print("Step 1: Starting createDepartment...");
    try {
      final tokenService = TokenService();
      print("Step 2: Ensuring access token is valid...");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        print("Error: Token is not valid. $_errorMessage");
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      print("Step 3: State updated to loading.");
      notifyListeners();

      // Get branch ID from global provider if not provided
      int finalBranchId = branchId;
      if (context != null && finalBranchId == 0) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        final branchIdString = selectedBranchProvider.selectedBranchId;
        if (branchIdString != null && branchIdString.isNotEmpty) {
          finalBranchId = int.tryParse(branchIdString) ?? 0;
        }
      }

      if (finalBranchId == 0) {
        _errorMessage = 'Please select a branch.';
        print("Error: Branch ID is required.");
        _isLoading = false;
        notifyListeners();
        return false;
      }

      print("Step 4: Using branch ID: $finalBranchId");

      final url = Uri.parse("${BaseUrl.apiUrl}Department/UpdateDepartment");
      print("Step 5: Making API call to URL: $url");

      final request = UpdateDepartmentModel(
        department: departmentName,
        description: description,
        branchId: finalBranchId,
        contactNumber: contactNumber,
        email: email ?? '',
        departmentId: departmentId,
        status: status ?? true,
      );

      print("Step 6: Request payload: ${request.toJson()}");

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

      final body = json.decode(response.body);
      print("Step 8: Decoded response body: $body");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final createResponse = UpdateDepartmentResponse.fromJson(body);
        _successMessage = createResponse.message;
        print("Step 9: Successfully updated department: $_successMessage");
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create department.";
        print("Error: API call failed with message: $_errorMessage");
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("Error: An exception occurred: $e");
      return false;
    } finally {
      _isLoading = false;
      print("Step 10: Finalizing create department, setting loading to false.");
      notifyListeners();
    }
  }

  /// Validates department data before submission
  String? validateDepartmentData({
    required String departmentName,
    String? contactNumber,
    String? email,
  }) {
    if (departmentName.isEmpty) {
      return "Department name is required";
    }

    if (contactNumber!.isEmpty) {
      return "Contact number is required";
    }
    if (email!.isEmpty) {
      return "Email is required";
    }

    if (email != null && email.isNotEmpty) {
      final emailRegex = RegExp(
        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
      );
      if (!emailRegex.hasMatch(email)) {
        return "Please enter a valid email address";
      }
    }

    return null;
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void clearData() {
    _isLoading = false;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
