// // providers/food_beverage/food_beverage_provider.dart
//
// import 'dart:convert';
// import 'package:flutter/cupertino.dart';
// import 'package:http/http.dart' as http;
// import '../../core/utils/constant.dart';
// import '../../core/utils/error_utils.dart';
// import '../../models/food_beverage/food_beverage_model.dart';
// import '../login/refresh_token_provider.dart';
//
// class FoodBeverageProvider with ChangeNotifier {
//   bool _isLoading = false;
//   String? _errorMessage;
//   List<FoodBeverage> _foodBeverages = [];
//   Pagination? _pagination;
//   int _currentPage = 1;
//   int _limit = 10;
//   String _searchQuery = '';
//   bool? _statusFilter;
//   int? _foodCategoryId;
//   int? _restaurantId;
//   bool? _isVegFilter;
//   List<int>? _typeId;
//   String? _fromDate;
//   String? _toDate;
//
//   // Sorting parameters
//   String? _orderBy;
//   String? _order;
//
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   List<FoodBeverage> get foodBeverages => _foodBeverages;
//   Pagination? get pagination => _pagination;
//   int get currentPage => _currentPage;
//   int get limit => _limit;
//   String? get orderBy => _orderBy;
//   String? get order => _order;
//
//   // Convert to UI models
//   List<FoodBeverageModel> get foodBeverageModels => _foodBeverages
//       .map((foodItem) => foodItem.toFoodBeverageModel())
//       .toList();
//
//   // Group by date for UI
//   Map<String, List<FoodBeverageModel>> get foodBeveragesByDate {
//     final Map<String, List<FoodBeverageModel>> grouped = {};
//
//     for (final foodItem in _foodBeverages) {
//       final date = _formatDate(foodItem.createdDate);
//       grouped.putIfAbsent(date, () => []).add(foodItem.toFoodBeverageModel());
//     }
//
//     return grouped;
//   }
//
//   String _formatDate(String dateString) {
//     try {
//       final date = DateTime.parse(dateString);
//       final day = date.day.toString().padLeft(2, '0');
//       final month = _getMonthName(date.month);
//       final year = date.year.toString();
//       return '$day $month $year';
//     } catch (e) {
//       return 'Unknown Date';
//     }
//   }
//
//   String _getMonthName(int month) {
//     const months = [
//       'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//       'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
//     ];
//     return months[month - 1];
//   }
//
//   void setSort(String orderBy, String order) {
//     switch (orderBy) {
//       case 'foodName':
//         _orderBy = 'foodName';
//         break;
//       case 'categoryName':
//         _orderBy = 'categoryName';
//         break;
//       case 'price':
//         _orderBy = 'price';
//         break;
//       case 'createdDate':
//         _orderBy = 'createdDate';
//         break;
//       default:
//         _orderBy = orderBy;
//     }
//     _order = order;
//     notifyListeners();
//   }
//
//   void clearSort() {
//     _orderBy = null;
//     _order = null;
//     notifyListeners();
//   }
//
//   Future<bool> fetchFoodBeverages({
//     int? page,
//     int? limit,
//     String? search,
//     bool? status,
//     int? foodCategoryId,
//     int? restaurantId,
//     bool? isVeg,
//     List<int>? typeId,
//     String? fromDate,
//     String? toDate,
//     String? orderBy,
//     String? order,
//     bool getAll = false,
//   }) async {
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
//
//       // Update parameters if provided
//       if (page != null) _currentPage = page;
//       if (limit != null) _limit = limit;
//       if (search != null) _searchQuery = search;
//       if (status != null) _statusFilter = status;
//       if (foodCategoryId != null) _foodCategoryId = foodCategoryId;
//       if (restaurantId != null) _restaurantId = restaurantId;
//       if (isVeg != null) _isVegFilter = isVeg;
//       if (typeId != null) _typeId = typeId;
//       if (fromDate != null) _fromDate = fromDate;
//       if (toDate != null) _toDate = toDate;
//
//
//       notifyListeners();
//
//       final url = Uri.parse("${BaseUrl.apiUrl}FoodAndBeverage/GetAllFoodItemsWithPaggination");
//
//       final request = FoodBeverageRequest(
//         paginationRequest: PaginationRequest(
//           page: _currentPage,
//           limit: getAll ? 1000 : _limit, // Use large number for getAll
//         ),
//         foodFilter: FoodFilter(
//           foodCategoryId: _foodCategoryId,
//           typeId: _typeId,
//           isVeg: _isVegFilter,
//           status: _statusFilter,
//           restaurantId: _restaurantId,
//           searchTerm: _searchQuery.isNotEmpty ? _searchQuery : null,
//           fromDate: _fromDate,
//           toDate: _toDate,
//           orderBy: _orderBy,
//           order: _order,
//           getAll: getAll,
//         ),
//       );
//
//       final response = await http.post(
//         url,
//         headers: {
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $accessToken",
//         },
//         body: json.encode(request.toJson()),
//       );
//
//       final body = json.decode(response.body);
//
//       if (response.statusCode == 200) {
//         final foodBeverageResponse = FoodBeverageResponse.fromJson(body);
//
//         if (foodBeverageResponse.data != null) {
//           if (page == 1 || page == null) {
//             _foodBeverages = foodBeverageResponse.data!.foodItem;
//           } else {
//             _foodBeverages.addAll(foodBeverageResponse.data!.foodItem);
//           }
//           _pagination = foodBeverageResponse.data!.pagination;
//         } else {
//           _foodBeverages = [];
//           _pagination = null;
//         }
//         return true;
//       } else {
//         _errorMessage = body['message'] ?? "Failed to fetch food & beverages.";
//         return false;
//       }
//     } catch (e) {
//       _errorMessage = ErrorUtils.extractErrorMessage(e);
//       return false;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   Future<bool> filterByStatus(String statusFilter) async {
//     switch (statusFilter) {
//       case "Active":
//         _statusFilter = true;
//         break;
//       case "Inactive":
//         _statusFilter = false;
//         break;
//       case "All Status":
//       default:
//         _statusFilter = null;
//         break;
//     }
//     return await fetchFoodBeverages(page: 1);
//   }
//
//   Future<bool> filterByRestaurant(int? restaurantId) async {
//     _restaurantId = restaurantId;
//     return await fetchFoodBeverages(page: 1);
//   }
//
//   Future<bool> filterByVeg(bool? isVeg) async {
//     _isVegFilter = isVeg;
//     return await fetchFoodBeverages(page: 1);
//   }
//
//   Future<bool> fetchAllFoodBeverages() async {
//     return await fetchFoodBeverages(getAll: true);
//   }
//
//   Future<bool> loadNextPage() async {
//     if (_pagination == null || _currentPage >= _pagination!.totalPages) {
//       return false;
//     }
//
//     return await fetchFoodBeverages(page: _currentPage + 1);
//   }
//
//   Future<bool> searchFoodBeverages(String query) async {
//     _searchQuery = query;
//     return await fetchFoodBeverages(page: 1);
//   }
//
//   Future<bool> refreshFoodBeverages() async {
//     _searchQuery = '';
//     _statusFilter = null;
//     _restaurantId = null;
//     _isVegFilter = null;
//     _typeId = null;
//     _fromDate = null;
//     _toDate = null;
//     clearSort();
//     return await fetchFoodBeverages(page: 1);
//   }
//
//   Future<bool> applySorting(String orderBy, String order) async {
//     setSort(orderBy, order);
//     return await fetchFoodBeverages(page: 1);
//   }
//
//   void clearData() {
//     _foodBeverages = [];
//     _pagination = null;
//     _errorMessage = null;
//     _currentPage = 1;
//     notifyListeners();
//   }
//
//   void clearError() {
//     _errorMessage = null;
//     notifyListeners();
//   }
//
//   FoodBeverage? getFoodBeverageById(int id) {
//     try {
//       return _foodBeverages.firstWhere((item) => item.foodBeverageId == id);
//     } catch (e) {
//       return null;
//     }
//   }
//
//   // Get unique restaurants for dropdown
//   List<String> get uniqueRestaurants {
//     final restaurants = _foodBeverages
//         .map((item) => item.restaurant.restaurantName)
//         .toSet()
//         .toList();
//     restaurants.insert(0, "By Restaurant");
//     return restaurants;
//   }
// }