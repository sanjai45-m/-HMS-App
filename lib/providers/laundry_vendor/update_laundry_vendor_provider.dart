import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundry_vendor/create_edit_laundry_vendor_request_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateLaundryVendorProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updateVendor({
    required int id,
    required String vendorName,
    required String gstNumber,
    required String contactPersonName,
    required String contactNumber,
    required String address,
    required String email,
    required bool status,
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

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage =
            responseBody['message'] ?? 'Vendor updated successfully';
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = responseBody['message'] ?? 'Failed to update vendor';
        _successMessage = null;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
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
}
