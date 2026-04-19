// providers/food/food_type_provider.dart

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/food/food_type_model.dart';
import '../login/refresh_token_provider.dart';

class FoodTypeProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<FoodType> _foodTypes = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<FoodType> get foodTypes => _foodTypes;

  /// Fetch all food types from API
  Future<bool> fetchAllFoodTypes() async {
    print("Step 1: Starting fetchAllFoodTypes");
    try {
      final tokenService = TokenService();
      print("Step 2: Ensuring access token is valid.");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        print("Step 2.1: Token is not valid. Session expired.");
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      print("Step 3: Setting loading state to true and notifying listeners.");
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}FoodAndBeverage/GetAllFoodType");
      print("Step 4: Preparing to make GET API call to URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );
      print(
        "Step 5: GET API call completed with status code: ${response.statusCode}",
      );
      print("Step 6: Decoding response body.");

      final body = json.decode(response.body);
      print("Step 6.1: Response body decoded: $body");

      if (response.statusCode == 200) {
        print("Step 7: Response status code is 200 (Success).");

        final foodTypeResponse = FoodTypeResponse.fromJson(body);
        _foodTypes = foodTypeResponse.foodTypes;

        print("Step 7.1: Successfully parsed ${_foodTypes.length} food types");
        print(
          "Step 7.2: Food types: ${_foodTypes.map((type) => type.foodTypeName).toList()}",
        );

        return true;
      } else {
        print("Step 8: Response status code is not 200. An error occurred.");
        _errorMessage = body['message'] ?? "Failed to fetch food types.";
        return false;
      }
    } catch (e) {
      print("Step 9: An exception occurred during the process: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      print(
        "Step 10: Finally block executed. Setting loading state to false and notifying listeners.",
      );
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear all data
  void clearData() {
    _foodTypes = [];
    _errorMessage = null;
    notifyListeners();
  }

  /// Get food type by name
  FoodType? getFoodTypeByName(String name) {
    try {
      return _foodTypes.firstWhere(
        (type) => type.foodTypeName.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Get food types by search query
  List<FoodType> searchFoodTypes(String query) {
    if (query.isEmpty) return _foodTypes;

    return _foodTypes
        .where(
          (type) =>
              type.foodTypeName.toLowerCase().contains(query.toLowerCase()) ||
              type.description.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  /// Get popular food types (you can customize this logic)
  List<FoodType> get popularFoodTypes {
    // Example: Return first 8 food types as popular
    return _foodTypes.take(8).toList();
  }

  /// Reset error message
  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }
}
