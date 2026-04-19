import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/food/food_item_model.dart';
import '../login/refresh_token_provider.dart';

class FoodItemsProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<FoodItem> _foodItems = [];
  int? _currentCategoryId;
  bool? _currentIsVegFilter;
  List<int> _currentFoodTypeIds = [];

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<FoodItem> get foodItems => _foodItems;

  int? get currentCategoryId => _currentCategoryId;

  bool? get currentIsVegFilter => _currentIsVegFilter;

  List<int> get currentFoodTypeIds => _currentFoodTypeIds;

  Future<bool> fetchFoodItemsByCategory(
    int categoryId, {
    bool? isVeg,
    List<int>? foodTypeIds,
    String? OrderBy,
    String? Order,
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
      _currentCategoryId = categoryId;
      _currentIsVegFilter = isVeg;
      _currentFoodTypeIds = foodTypeIds ?? [];
      notifyListeners();

      String url =
          "${BaseUrl.apiUrl}FoodAndBeverage/GetFoodItemsByCategory?categoryId=$categoryId";
      if (isVeg != null) {
        url += "&IsVeg=$isVeg";
      }
      if (Order != null) {
        OrderBy = 'price';
        url += "&OrderBy=$OrderBy&Order=$Order";
      }
      final uri = Uri.parse(url);

      final requestBody = foodTypeIds != null && foodTypeIds.isNotEmpty
          ? json.encode(foodTypeIds)
          : json.encode([]);

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );
      final body = json.decode(response.body);
print('The url is $url');
log('The response is $body');
      if (response.statusCode == 200) {
        final List<dynamic>? foodItemsRaw = body is List<dynamic> ? body : null;

        if (foodItemsRaw != null) {
          _foodItems = foodItemsRaw
              .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _foodItems = [];
        }

        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch food items.";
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
    _foodItems = [];
    _errorMessage = null;
    _currentCategoryId = null;
    _currentIsVegFilter = null;
    _currentFoodTypeIds = [];
    notifyListeners();
  }

  Future<bool> applyVegFilter(int categoryId, bool? isVeg) async {
    return await fetchFoodItemsByCategory(
      categoryId,
      isVeg: isVeg,
      foodTypeIds: _currentFoodTypeIds,
    );
  }

  Future<bool> applyFoodTypeFilter(
    int categoryId,
    List<int> foodTypeIds,
  ) async {
    return await fetchFoodItemsByCategory(
      categoryId,
      isVeg: _currentIsVegFilter,
      foodTypeIds: foodTypeIds,
    );
  }

  Future<bool> clearVegFilter(int categoryId) async {
    return await fetchFoodItemsByCategory(
      categoryId,
      isVeg: null,
      foodTypeIds: _currentFoodTypeIds,
    );
  }

  Future<bool> clearFoodTypeFilter(int categoryId) async {
    return await fetchFoodItemsByCategory(
      categoryId,
      isVeg: _currentIsVegFilter,
      OrderBy: null,
      Order: null,
      foodTypeIds: [],
    );
  }

  List<FoodItem> searchFoodItems(String query) {
    if (query.isEmpty) return _foodItems;

    return _foodItems
        .where(
          (foodItem) =>
              foodItem.foodName.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  List<FoodItem> get availableFoodItems {
    return _foodItems.where((foodItem) => foodItem.quantity > 0).toList();
  }

  List<FoodItem> getFoodItemsByType(String foodTypeName) {
    return _foodItems
        .where(
          (foodItem) => foodItem.foodTypes.any(
            (type) =>
                type.foodTypeName.toLowerCase() == foodTypeName.toLowerCase(),
          ),
        )
        .toList();
  }

  String? get currentVegFilterDisplay {
    if (_currentIsVegFilter == null) return null;
    return _currentIsVegFilter! ? "Veg" : "Non Veg";
  }

  bool get hasActiveFilters {
    return _currentIsVegFilter != null || _currentFoodTypeIds.isNotEmpty;
  }
}
