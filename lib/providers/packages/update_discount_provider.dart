// providers/package/update_discount_provider.dart
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/package/update_discount_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateDiscountProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Updates discount percentages for multiple packages
  Future<bool> updatePackageDiscounts({
    required Map<int, double> packageDiscounts,
    BuildContext? context,
  }) async {
    print("Step 1: Starting updatePackageDiscounts...");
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

      // Filter out packages with 0 discount if needed, or keep all
      final discountList = packageDiscounts.entries
          .where(
            (entry) => entry.value > 0,
          ) // Only include packages with discount
          .map(
            (entry) => PackageDiscount(
              packageId: entry.key,
              discountPercentage: entry.value,
            ),
          )
          .toList();

      print("Step 4: Updating discounts for ${discountList.length} packages");

      if (discountList.isEmpty) {
        _successMessage = "No discounts to update.";
        print("Info: No discounts to update.");
        _isLoading = false;
        notifyListeners();
        return true;
      }

      final url = Uri.parse("${BaseUrl.apiUrl}TouristPackage/UpdateDiscount");
      print("Step 5: Making API call to URL: $url");

      // Create the request payload
      final requestPayload = discountList
          .map((discount) => discount.toJson())
          .toList();

      print("Step 6: Request payload: $requestPayload");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestPayload), // Direct array encoding
      );

      print(
        "Step 7: Received response with status code: ${response.statusCode}",
      );

      final body = json.decode(response.body);
      print("Step 8: Decoded response body: $body");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final updateResponse = UpdateDiscountResponse.fromJson(body);
        _successMessage = updateResponse.message.isNotEmpty
            ? updateResponse.message
            : "Discounts updated successfully!";
        print("Step 9: Successfully updated discounts: $_successMessage");
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to update discounts.";
        print("Error: API call failed with message: $_errorMessage");
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("Error: An exception occurred: $e");
      return false;
    } finally {
      _isLoading = false;
      print("Step 10: Finalizing update discounts, setting loading to false.");
      notifyListeners();
    }
  }

  /// Validates discount data before submission
  String? validateDiscountData(Map<int, double> packageDiscounts) {
    if (packageDiscounts.isEmpty) {
      return "No package discounts to update";
    }

    // Check if any discount percentage is invalid
    for (final entry in packageDiscounts.entries) {
      if (entry.value < 0 || entry.value > 100) {
        return "Discount percentage must be between 0 and 100 for package ID: ${entry.key}";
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
