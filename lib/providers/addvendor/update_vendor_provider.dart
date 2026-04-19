// providers/food/create_food_item_provider.dart
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/addvendor/create_vendor.dart';
import 'package:hms_backoffice/models/addvendor/update_vendor_model.dart';
import 'package:hms_backoffice/views/vendor/lib/screen/vendor/vendorscreen.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class UpdateVendorProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<UpdateVendorModel>? _foodItems; // Use prefixed type

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<UpdateVendorModel>? get foodItems => _foodItems; // Use prefixed type

  Future<bool> UpdateVendorDetails(
    UpdateVendorModel vendordetails,
    BuildContext context,
  ) async {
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
      _foodItems = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Vendor/UpdateVendor");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(vendordetails.toJson()),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        // Only set success message, don't try to parse the response as CreateVendorModel
        _successMessage = body['message'] ?? "Vendor updated successfully";

        // Navigate after a short delay to show the success message
        Future.delayed(const Duration(milliseconds: 1500), () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => VendorScreen()),
          );
        });

        notifyListeners();
        return true;
      } else {
        print('Error response: ${response.body}');
        _errorMessage = body['message'] ?? "Failed to create vendor.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('Exception: $e');
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    _foodItems = null;
    notifyListeners();
  }
}
