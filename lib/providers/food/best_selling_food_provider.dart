import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/food/best_selling_food_model.dart';
import '../login/refresh_token_provider.dart';

class BestSellingFoodProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isFetching = false;
  String? _errorMessage;
  List<BestSellingFoodModel> _bestSellingFoods = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<BestSellingFoodModel> get bestSellingFoods => _bestSellingFoods;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  Future<bool> fetchBestSellingFoodItems({int? restaurantId}) async {
    if (_isFetching) {
      print('Already fetching bestsellers, skipping...');
      return false;
    }

    _isFetching = true;
    _setLoading(true);
    _setError(null);

    try {
      // If no restaurantId is provided, clear the list and return (avoid sending ?restaurantId=null)
      if (restaurantId == null) {
        _bestSellingFoods = [];
        notifyListeners();
        return true;
      }

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        _setLoading(false);
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final uri = Uri.parse("${BaseUrl.apiUrl}FoodAndBeverage/BestSellingFoodItems")
          .replace(queryParameters: {'restaurantId': restaurantId.toString()});

      final response = await http.get(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body is List) {
          _bestSellingFoods = body
              .map((item) => BestSellingFoodModel.fromJson(item))
              .toList();
          _bestSellingFoods.sort(
                (a, b) => b.sellingPercentage.compareTo(a.sellingPercentage),
          );
          print('Fetched ${_bestSellingFoods.length} bestsellers');
        } else {
          _bestSellingFoods = [];
          print('No bestsellers found or invalid response format');
        }
        notifyListeners();
        return true;
      } else {
        _setError(
          body is Map
              ? (body['message'] ?? ErrorUtils.extractErrorMessage(body))
              : ErrorUtils.extractErrorMessage(response),
        );
        return false;
      }
    } catch (e) {
      _setError(ErrorUtils.extractErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
      _isFetching = false;
    }
  }



  BestSellingFoodModel? getFoodItemById(int id) {
    try {
      return _bestSellingFoods.firstWhere((item) => item.foodBeverageId == id);
    } catch (e) {
      return null;
    }
  }

  /// Get top N best selling items
  List<BestSellingFoodModel> getTopItems(int count) {
    if (_bestSellingFoods.length <= count) {
      return _bestSellingFoods;
    }
    return _bestSellingFoods.sublist(0, count);
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear all data
  void clearData() {
    _bestSellingFoods = [];
    _errorMessage = null;
    notifyListeners();
  }
}
