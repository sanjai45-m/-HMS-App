// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/cupertino.dart';
// import 'package:http/http.dart' as http;
//
// import '../../core/utils/constant.dart';
// import '../../core/utils/error_utils.dart';
// import '../../payroll/restaurant/getall_restaurant_model.dart';
// import '../login/refresh_token_provider.dart';
//
// class RestaurantProvider with ChangeNotifier {
//   bool _isLoading = false;
//   bool _isLoadingAll = false;
//   String? _errorMessage;
//   String? _errorMessageAll;
//   RestaurantModel? _restaurantData;
//   List<RestaurantModel> _allRestaurants = [];
//
//   // Getters
//   bool get isLoading => _isLoading;
//   bool get isLoadingAll => _isLoadingAll;
//   String? get errorMessage => _errorMessage;
//   String? get errorMessageAll => _errorMessageAll;
//   RestaurantModel? get restaurantData => _restaurantData;
//   List<RestaurantModel> get allRestaurants => _allRestaurants;
//
//   Future<bool> fetchRestaurantById({required int restaurantId}) async {
//     try {
//       final tokenService = TokenService();
//       final isTokenValid = await tokenService.ensureValidAccessToken();
//
//       if (!isTokenValid) {
//         _errorMessage = 'Session expired. Please log in again.';
//         notifyListeners();
//         return false;
//       }
//
//       final accessToken = await tokenService.storage.read(key: 'access_token');
//
//       _isLoading = true;
//       _errorMessage = null;
//       notifyListeners();
//
//       final url = "${BaseUrl.apiUrl}Restaurant/GetRestaurantById?restaurantId=$restaurantId";
//
//       log("Fetching restaurant details from: $url");
//
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $accessToken",
//         },
//       );
//
//       log("Response status: ${response.statusCode}");
//       log("Response body: ${response.body}");
//
//       final body = json.decode(response.body);
//
//       if (response.statusCode == 200) {
//         _restaurantData = RestaurantModel.fromJson(body);
//         log("Successfully fetched restaurant: ${_restaurantData?.restaurantName}");
//         return true;
//       } else {
//         _errorMessage = body['message'] ?? "Failed to fetch restaurant details.";
//         log("Error fetching restaurant: $_errorMessage");
//         return false;
//       }
//     } catch (e) {
//       _errorMessage = ErrorUtils.extractErrorMessage(e);
//       log("Exception in fetchRestaurantById: $_errorMessage");
//       return false;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   // Fetch all restaurants
//   Future<bool> fetchAllRestaurants() async {
//     try {
//       final tokenService = TokenService();
//       final isTokenValid = await tokenService.ensureValidAccessToken();
//
//       if (!isTokenValid) {
//         _errorMessageAll = 'Session expired. Please log in again.';
//         notifyListeners();
//         return false;
//       }
//
//       final accessToken = await tokenService.storage.read(key: 'access_token');
//
//       _isLoadingAll = true;
//       _errorMessageAll = null;
//       notifyListeners();
//
//       // Update this URL to match your actual endpoint for getting all restaurants
//       final url = "${BaseUrl.apiUrl}Restaurant/GetAllRestaurants";
//
//       log("Fetching all restaurants from: $url");
//
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $accessToken",
//         },
//       );
//
//       log("Response status: ${response.statusCode}");
//       log("Response body: ${response.body}");
//
//       final body = json.decode(response.body);
//
//       if (response.statusCode == 200) {
//         // Handle different response formats
//         if (body is List) {
//           // Direct array response
//           _allRestaurants = body.map((item) => RestaurantModel.fromJson(item)).toList();
//         } else if (body is Map && body.containsKey('data') && body['data'] is List) {
//           // Wrapped in data object
//           _allRestaurants = (body['data'] as List)
//               .map((item) => RestaurantModel.fromJson(item))
//               .toList();
//         } else if (body is Map && body.containsKey('restaurants')) {
//           // Alternative wrapper key
//           _allRestaurants = (body['restaurants'] as List)
//               .map((item) => RestaurantModel.fromJson(item))
//               .toList();
//         } else {
//           _errorMessageAll = "Unexpected response format";
//           log("Unexpected response format: $body");
//           return false;
//         }
//
//         log("Successfully fetched ${_allRestaurants.length} restaurants");
//         return true;
//       } else {
//         _errorMessageAll = body['message'] ?? "Failed to fetch restaurants.";
//         log("Error fetching all restaurants: $_errorMessageAll");
//         return false;
//       }
//     } catch (e) {
//       _errorMessageAll = ErrorUtils.extractErrorMessage(e);
//       log("Exception in fetchAllRestaurants: $_errorMessageAll");
//       return false;
//     } finally {
//       _isLoadingAll = false;
//       notifyListeners();
//     }
//   }
//
//   // Clear all data
//   void clearData() {
//     _restaurantData = null;
//     _errorMessage = null;
//     notifyListeners();
//   }
//
//   // Clear all restaurants data
//   void clearAllRestaurants() {
//     _allRestaurants = [];
//     _errorMessageAll = null;
//     notifyListeners();
//   }
//
//   // Clear all provider data
//   void clearAllData() {
//     _restaurantData = null;
//     _allRestaurants = [];
//     _errorMessage = null;
//     _errorMessageAll = null;
//     notifyListeners();
//   }
//
//   // Helper method to get active operating days for current restaurant
//   List<OperatingDay> getActiveOperatingDays() {
//     return _restaurantData?.operatingDays.where((day) => day.status).toList() ?? [];
//   }
//
//   // Helper method to get active cuisines for current restaurant
//   List<Cuisine> getActiveCuisines() {
//     return _restaurantData?.cuisines.where((cuisine) => cuisine.status).toList() ?? [];
//   }
//
//   // Helper method to get active restaurant types for current restaurant
//   List<RestaurantType> getActiveRestaurantTypes() {
//     return _restaurantData?.restaurantTypes.where((type) => type.status).toList() ?? [];
//   }
//
//   // Helper method to get active operating days for all restaurants
//   List<OperatingDay> getActiveOperatingDaysForRestaurant(RestaurantModel restaurant) {
//     return restaurant.operatingDays.where((day) => day.status).toList();
//   }
//
//   // Helper method to get active cuisines for all restaurants
//   List<Cuisine> getActiveCuisinesForRestaurant(RestaurantModel restaurant) {
//     return restaurant.cuisines.where((cuisine) => cuisine.status).toList();
//   }
//
//   // Helper method to get active restaurant types for all restaurants
//   List<RestaurantType> getActiveRestaurantTypesForRestaurant(RestaurantModel restaurant) {
//     return restaurant.restaurantTypes.where((type) => type.status).toList();
//   }
//
//   // Check if current restaurant is currently open
//   bool get isCurrentlyOpen {
//     if (_restaurantData == null) return false;
//
//     final now = DateTime.now();
//     final currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
//     final currentDay = now.weekday;
//
//     final isOperatingDay = _restaurantData!.operatingDays.any((day) =>
//     day.status && _getDayIdFromDateTime(now) == day.dayId);
//
//     if (!isOperatingDay) return false;
//
//     return currentTime.compareTo(_restaurantData!.openingTime) >= 0 &&
//         currentTime.compareTo(_restaurantData!.closingTime) <= 0;
//   }
//
//   // Check if a specific restaurant is currently open
//   bool isRestaurantOpen(RestaurantModel restaurant) {
//     final now = DateTime.now();
//     final currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
//     final currentDay = now.weekday;
//
//     final isOperatingDay = restaurant.operatingDays.any((day) =>
//     day.status && _getDayIdFromDateTime(now) == day.dayId);
//
//     if (!isOperatingDay) return false;
//
//     return currentTime.compareTo(restaurant.openingTime) >= 0 &&
//         currentTime.compareTo(restaurant.closingTime) <= 0;
//   }
//
//   // Get restaurant names for dropdown (convenience method)
//   List<String> getRestaurantNames() {
//     return _allRestaurants
//         .map((restaurant) => restaurant.restaurantName ?? 'Unnamed Restaurant')
//         .where((name) => name.isNotEmpty)
//         .toList();
//   }
//
//   // Get restaurant by name
//   RestaurantModel? getRestaurantByName(String name) {
//     return _allRestaurants.firstWhere(
//           (restaurant) => restaurant.restaurantName == name,
//       orElse: () => throw StateError('Restaurant not found'),
//     );
//   }
//
//   // Get restaurant by ID from all restaurants list
//   RestaurantModel? getRestaurantByIdFromList(int id) {
//     try {
//       return _allRestaurants.firstWhere(
//             (restaurant) => restaurant.restaurantId == id,
//       );
//     } catch (e) {
//       return null;
//     }
//   }
//
//   int _getDayIdFromDateTime(DateTime dateTime) {
//     return dateTime.weekday + 1;
//   }
//
//   // Refresh both single restaurant and all restaurants
//   Future<void> refreshAllData({int? restaurantId}) async {
//     if (restaurantId != null) {
//       await fetchRestaurantById(restaurantId: restaurantId);
//     }
//     await fetchAllRestaurants();
//   }
// }