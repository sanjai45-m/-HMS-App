import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundry_vendor/create_edit_laundry_vendor_request_model.dart';
import '../../models/travel_agent/create_agent_response.dart';
import '../login/refresh_token_provider.dart';

class CreateLaundryVendorProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  TAgentData? _createdAgent;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  TAgentData? get createdAgent => _createdAgent;

  Future<bool> createVendor({
    required String vendorName,
    required String contactPersonName,
    required String contactNumber,
    required String address,
    required String gstNumber,
    required String email,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        _createdAgent = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      _createdAgent = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryVendor/CreateLaundryVendor",
      );

      final request = CreateLaundryVendorRequest(
        vendorName: vendorName,
        gstNumber: gstNumber,
        contactPersonName: contactPersonName,
        contactNumber: contactNumber,
        address: address,
        email: email,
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
        final createResponse = CreateTAgentResponse.fromJson(body);
        _successMessage = createResponse.message;
        _createdAgent = createResponse.data;
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create Laundry Vendor.";
        _successMessage = null;
        _createdAgent = null;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      _createdAgent = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateLaundryVendor({
    required int id,
    required String vendorName,
    required String gstNumber,
    required String contactPersonName,
    required String contactNumber,
    required String address,
    required bool status,
    required String email,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        _createdAgent = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      _createdAgent = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryVendor/UpdateLaundryVendor",
      );

      final request = UpdateLaundryVendorRequest(
        laundryVendorId: id,
        vendorName: vendorName,
        gstNumber: gstNumber,
        contactPersonName: contactPersonName,
        contactNumber: contactNumber,
        address: address,
        email: email,
        status: status,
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
        final createResponse =
            body['message'] ?? "Laundry Vendor Updated Successfully";
        _successMessage = createResponse.message;
        _createdAgent = createResponse.data;
        _errorMessage = null;
        return true;
      } else {
        print('${response.statusCode}');
        _errorMessage = body['message'] ?? "Failed to create agent.";
        _successMessage = null;
        _createdAgent = null;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      _createdAgent = null;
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

  void clearAgentData() {
    _createdAgent = null;
    notifyListeners();
  }
}
