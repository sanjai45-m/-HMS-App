import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/food_category/food_category_filter_model.dart';
import '../../models/food_category/food_category_model.dart';
import '../../models/food_category/food_category_response_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class FoodCategoryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<FoodCategoryModel> _foodCategories = [];
  int? _selectedRestaurantId;
  PaginationInfo? _paginationInfo;

  String? _selectedStatus;
  String? _selectedRestaurant;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  String? _selectedOrderBy;
  String? _selectedOrder;

  List<int> _restaurantIds = [];
  String? _branchId;

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  FoodCategoryProvider() {
    _setupSearchListener();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<FoodCategoryModel> get foodCategories => _getFilteredFoodCategories();
  List<FoodCategoryModel> get allFoodCategories => _foodCategories;
  int? get selectedRestaurantId => _selectedRestaurantId;
  String? get selectedStatus => _selectedStatus;
  String? get selectedRestaurant => _selectedRestaurant;
  String get searchQuery => _searchQuery;
  TextEditingController get searchController => _searchController;
  PaginationInfo? get paginationInfo => _paginationInfo;

  List<int> get restaurantIds => _restaurantIds;
  String? get selectedOrderBy => _selectedOrderBy;
  String? get selectedOrder => _selectedOrder;
  String? get branchId => _branchId;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess(String? msg) {
    _successMessage = msg;
    notifyListeners();
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      if (_searchController.text.isNotEmpty) {
        _debounceSearch();
      } else {
        _debounceTimer?.cancel();
        _searchQuery = '';
        fetchAllFoodCategories();
      }
    });
  }

  void _debounceSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = _searchController.text;
      fetchAllFoodCategories();
    });
  }

  Future<bool> fetchAllFoodCategories({BuildContext? context}) async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        _setLoading(false);
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      String? currentBranchId = _branchId;
      if (context != null && currentBranchId == null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        currentBranchId = selectedBranchProvider.selectedBranchId;
        _branchId = currentBranchId;
      }

      int? branchIdInt;
      if (currentBranchId != null && currentBranchId.isNotEmpty) {
        branchIdInt = int.tryParse(currentBranchId);
      }

      final filter = Filter(
        status: _selectedStatus != null && _selectedStatus != "By Status"
            ? _selectedStatus!.toLowerCase() == 'active'
            : null,
        restaurantId: _selectedRestaurantId,
        branchId: branchIdInt,
        searchTerm: _searchQuery.isNotEmpty ? _searchQuery : null,
        orderBy: _selectedOrderBy,
        order: _selectedOrder,
        getAll: false,
      );

      final requestBody = FoodCategoryFilter(
        pagination: Pagination(page: 1, limit: 10),
        filter: filter,
      );
      print('Request  Body: ${requestBody.toJson()}');

      final uri = Uri.parse(
        "${BaseUrl.apiUrl}FoodCategory/GetAllFoodCategories",
      );

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(requestBody.toJson()),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final responseData = FoodCategoryResponse.fromJson(body);

        _foodCategories = responseData.data.categories;
        _paginationInfo = responseData.data.pagination;

        _setSuccess(responseData.message);
        return true;
      } else {
        _setError('Failed to fetch categories: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _setError(ErrorUtils.extractErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  List<Map<String, dynamic>> getUniqueRestaurants() {
    final Map<int, Map<String, dynamic>> uniqueRestaurants = {};

    for (final category in _foodCategories) {
      final restaurantId = category.restaurantId;
      final restaurantName = category.restaurantName;

      if (restaurantId != null &&
          restaurantName != null &&
          restaurantName.isNotEmpty &&
          !uniqueRestaurants.containsKey(restaurantId)) {
        uniqueRestaurants[restaurantId] = {
          'restaurantId': restaurantId,
          'restaurantName': restaurantName,
        };
      }
    }

    final restaurantList = uniqueRestaurants.values.toList();
    restaurantList.sort(
      (a, b) => (a['restaurantName'] as String).compareTo(
        b['restaurantName'] as String,
      ),
    );

    return restaurantList;
  }

  // Add this to FoodCategoryProvider
  void setInitialFilters({
    required String branchId,
    String? status,
    String? restaurant,
    int? restaurantId,
    String? orderBy,
    String? order,
  }) {
    _branchId = branchId;
    _selectedStatus = status;
    _selectedRestaurant = restaurant;
    _selectedRestaurantId = restaurantId;
    _selectedOrderBy = orderBy;
    _selectedOrder = order;
    _searchQuery = '';
    _searchController.clear();
    notifyListeners();
  }

  void setStatusFilter(String? status) {
    _selectedStatus = status;
    fetchAllFoodCategories();
  }

  void setRestaurantFilter(String? restaurant, {int? restaurantId}) {
    _selectedRestaurant = restaurant;

    if (restaurant == null || restaurant == "By Restaurant") {
      _selectedRestaurant = null;
      _selectedRestaurantId = null;
    } else if (restaurantId != null) {
      _selectedRestaurantId = restaurantId;
    }

    notifyListeners();
    fetchAllFoodCategories();
  }

  void setSorting(String? orderBy, String? order) {
    _selectedOrderBy = orderBy;
    _selectedOrder = order;

    fetchAllFoodCategories();
  }

  void setBranchIdWithoutFetch(String? branchId) {
    _branchId = branchId;
    notifyListeners();
  }

  void clearFiltersWithoutFetch() {
    _selectedStatus = null;
    _selectedRestaurant = null;
    _selectedRestaurantId = null;
    _searchQuery = '';
    _searchController.clear();
    _selectedOrderBy = null;
    _selectedOrder = null;
    notifyListeners();
  }

  void setBranchId(String? branchId, {bool fetch = true}) {
    _branchId = branchId;
    if (fetch) {
      fetchAllFoodCategories();
    } else {
      notifyListeners();
    }
  }

  void clearFilters({bool fetch = true}) {
    _selectedStatus = null;
    _selectedRestaurant = null;
    _selectedRestaurantId = null;
    _searchQuery = '';
    _searchController.clear();
    _selectedOrderBy = null;
    _selectedOrder = null;

    if (fetch) {
      fetchAllFoodCategories();
    } else {
      notifyListeners();
    }
  }

  void setRestaurantIds(List<int> ids, {bool fetchNow = true}) {
    _restaurantIds = ids;
    _foodCategories = [];
    notifyListeners();
    if (fetchNow) {
      fetchAllFoodCategories();
    }
  }

  List<FoodCategoryModel> _getFilteredFoodCategories() {
    List<FoodCategoryModel> filtered = List.from(_foodCategories);

    filtered.sort((a, b) {
      if (_selectedOrderBy != null && _selectedOrder != null) {
        late int comparison;

        switch (_selectedOrderBy) {
          case 'categoryName':
            comparison = a.foodCategoryName.toLowerCase().compareTo(
              b.foodCategoryName.toLowerCase(),
            );
            break;
          case 'createdDate':
            comparison = a.createdDate.compareTo(b.createdDate);
            break;
          default:
            comparison = 0;
        }

        return _selectedOrder == 'desc' ? -comparison : comparison;
      } else {
        return b.createdDate.compareTo(a.createdDate);
      }
    });

    return filtered;
  }

  Map<String, List<FoodCategoryModel>> getFoodCategoriesGroupedByDate() {
    final filteredCategories = _getFilteredFoodCategories();
    final Map<String, List<FoodCategoryModel>> grouped = {};

    for (final category in filteredCategories) {
      final dateKey = _formatDate(category.updatedDate ?? category.createdDate);
      grouped.putIfAbsent(dateKey, () => []).add(category);
    }

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => _parseDate(b.key).compareTo(_parseDate(a.key)));

    return Map.fromEntries(sortedEntries);
  }

  String _formatDate(DateTime date) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;
    return "$day $month $year";
  }

  DateTime _parseDate(String date) {
    final parts = date.split(" ");
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    final day = int.parse(parts[0]);
    final month = months.indexOf(parts[1]) + 1;
    final year = int.parse(parts[2]);
    return DateTime(year, month, day);
  }

  Future<void> refreshData({BuildContext? context}) async {
    await fetchAllFoodCategories(context: context);
  }

  void clear() {
    _foodCategories = [];
    _paginationInfo = null;
    _errorMessage = null;
    _successMessage = null;
    _branchId = null;
    clearFilters();
    notifyListeners();
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }
}

// import 'dart:async';
// import 'dart:convert';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;
//
// import '../../core/utils/constant.dart';
// import '../../core/utils/error_utils.dart';
// import '../../models/food_category/food_category_model.dart';
// import '../login/refresh_token_provider.dart';
//
// class FoodCategoryProvider with ChangeNotifier {
//   bool _isLoading = false;
//   String? _errorMessage;
//   String? _successMessage;
//   List<FoodCategoryModel> _foodCategories = [];
//   int? _selectedRestaurantId;
//
//   String? _selectedStatus;
//   String? _selectedRestaurant;
//   String _searchQuery = '';
//   final TextEditingController _searchController = TextEditingController();
//   Timer? _debounceTimer;
//
//   String? _selectedOrderBy;
//   String? _selectedOrder;
//
//   List<int> _restaurantIds = [];
//
//   final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
//
//   FoodCategoryProvider() {
//     _setupSearchListener();
//   }
//
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   String? get successMessage => _successMessage;
//   List<FoodCategoryModel> get foodCategories => _getFilteredFoodCategories();
//   List<FoodCategoryModel> get allFoodCategories => _foodCategories;
//   int? get selectedRestaurantId => _selectedRestaurantId;
//   String? get selectedStatus => _selectedStatus;
//   String? get selectedRestaurant => _selectedRestaurant;
//   String get searchQuery => _searchQuery;
//   TextEditingController get searchController => _searchController;
//
//   List<int> get restaurantIds => _restaurantIds;
//   String? get selectedOrderBy => _selectedOrderBy;
//   String? get selectedOrder => _selectedOrder;
//
//   void _setLoading(bool val) {
//     _isLoading = val;
//     notifyListeners();
//   }
//
//   void _setError(String? msg) {
//     _errorMessage = msg;
//     notifyListeners();
//   }
//
//   void _setSuccess(String? msg) {
//     _successMessage = msg;
//     notifyListeners();
//   }
//
//   void _setupSearchListener() {
//     _searchController.addListener(() {
//       if (_searchController.text.isNotEmpty) {
//         _debounceSearch();
//       } else {
//         _debounceTimer?.cancel();
//         _searchQuery = '';
//         notifyListeners();
//       }
//     });
//   }
//
//   void _debounceSearch() {
//     _debounceTimer?.cancel();
//     _debounceTimer = Timer(const Duration(milliseconds: 250), () {
//       _searchQuery = _searchController.text;
//       notifyListeners();
//     });
//   }
//
//   Future<bool> fetchAllFoodCategories() async {
//     _setLoading(true);
//     _setError(null);
//     _setSuccess(null);
//
//     try {
//       final tokenService = TokenService();
//       final isTokenValid = await tokenService.ensureValidAccessToken();
//
//       if (!isTokenValid) {
//         _setError('Session expired. Please log in again.');
//         _setLoading(false);
//         return false;
//       }
//
//       final accessToken = await tokenService.storage.read(key: 'access_token');
//       List<FoodCategoryModel> allCategories = [];
//
//       for (int restaurantId in _restaurantIds) {
//         final uri = Uri.parse(
//           "${BaseUrl.apiUrl}FoodCategory/GetAllFoodCategories?restaurantId=$restaurantId",
//         );
//
//         final response = await http.get(
//           uri,
//           headers: {
//             "Content-Type": "application/json",
//             if (accessToken != null) "Authorization": "Bearer $accessToken",
//           },
//         );
//
//         final body = response.body.isNotEmpty
//             ? json.decode(response.body)
//             : null;
//
//         if (response.statusCode == 200) {
//           if (body is List) {
//             allCategories.addAll(
//               body.map((item) => FoodCategoryModel.fromJson(item)).toList(),
//             );
//           }
//         } else {
//           print('Error fetching categories for restaurant $restaurantId');
//         }
//       }
//
//       _foodCategories = allCategories;
//       if (_selectedOrderBy != null && _selectedOrder != null) {
//         _applySortingToOriginalList();
//       }
//       _setSuccess('Food categories fetched successfully.');
//       return true;
//     } catch (e) {
//       _setError(ErrorUtils.extractErrorMessage(e));
//       return false;
//     } finally {
//       _setLoading(false);
//     }
//   }
//
//   void setStatusFilter(String? status) {
//     _selectedStatus = status;
//     notifyListeners();
//   }
//
//   void setRestaurantFilter(String? restaurant, {int? restaurantId}) {
//     _selectedRestaurant = restaurant;
//
//     if (restaurant == null || restaurant == "By Restaurant") {
//       _selectedRestaurant = null;
//     } else if (restaurantId != null) {
//       _selectedRestaurantId = restaurantId;
//     }
//
//     notifyListeners();
//
//     if (_selectedRestaurantId != null) {
//       fetchAllFoodCategories();
//     }
//   }
//
//   void setSorting(String? orderBy, String? order) {
//     _selectedOrderBy = orderBy;
//     _selectedOrder = order;
//
//     if (orderBy != null && order != null) {
//       _applySortingToOriginalList();
//     } else {
//       _foodCategories.sort((a, b) => b.createdDate.compareTo(a.createdDate));
//     }
//
//     notifyListeners();
//   }
//
//   void _applySortingToOriginalList() {
//     if (_selectedOrderBy != null && _selectedOrder != null) {
//       _foodCategories.sort((a, b) {
//         int comparison = 0;
//
//         switch (_selectedOrderBy) {
//           case 'categoryName':
//             comparison = a.foodCategoryName.toLowerCase().compareTo(
//               b.foodCategoryName.toLowerCase(),
//             );
//             break;
//           case 'createdDate':
//             comparison = a.createdDate.compareTo(b.createdDate);
//             break;
//           default:
//             comparison = 0;
//         }
//
//         return _selectedOrder == 'desc' ? -comparison : comparison;
//       });
//     } else {
//       _foodCategories.sort((a, b) => b.createdDate.compareTo(a.createdDate));
//     }
//   }
//
//   void clearFilters() {
//     _selectedStatus = null;
//     _selectedRestaurant = null;
//     _searchQuery = '';
//     _searchController.clear();
//     _selectedOrderBy = null;
//     _selectedOrder = null;
//     _foodCategories.sort((a, b) => b.createdDate.compareTo(a.createdDate));
//
//     notifyListeners();
//   }
//
//   void setRestaurantIds(List<int> ids, {bool fetchNow = true}) {
//     _restaurantIds = ids;
//     _foodCategories = [];
//     notifyListeners();
//     if (fetchNow) {
//       fetchAllFoodCategories();
//     }
//   }
//
//   List<FoodCategoryModel> _getFilteredFoodCategories() {
//     List<FoodCategoryModel> filtered = List.from(_foodCategories);
//
//     if (_selectedStatus != null &&
//         _selectedStatus!.isNotEmpty &&
//         _selectedStatus != "By Status") {
//       final bool statusValue = _selectedStatus!.toLowerCase() == 'active';
//       filtered = filtered
//           .where((category) => category.status == statusValue)
//           .toList();
//     }
//
//     if (_selectedRestaurant != null &&
//         _selectedRestaurant!.isNotEmpty &&
//         _selectedRestaurant != "By Restaurant") {
//       filtered = filtered
//           .where(
//             (category) =>
//                 category.restaurantName.toLowerCase() ==
//                 _selectedRestaurant!.toLowerCase(),
//           )
//           .toList();
//     }
//
//     if (_searchQuery.isNotEmpty) {
//       final query = _searchQuery.toLowerCase();
//       filtered = filtered
//           .where(
//             (category) =>
//                 category.foodCategoryName.toLowerCase().contains(query) ||
//                 category.restaurantName.toLowerCase().contains(query) ||
//                 (category.description.toLowerCase().contains(query)),
//           )
//           .toList();
//     }
//
//     filtered.sort((a, b) {
//       if (_selectedOrderBy != null && _selectedOrder != null) {
//         late int comparison;
//
//         switch (_selectedOrderBy) {
//           case 'categoryName':
//             comparison = a.foodCategoryName.toLowerCase().compareTo(
//               b.foodCategoryName.toLowerCase(),
//             );
//             break;
//           case 'createdDate':
//             comparison = a.createdDate.compareTo(b.createdDate);
//             break;
//           default:
//             comparison = 0;
//         }
//
//         return _selectedOrder == 'desc' ? -comparison : comparison;
//       } else {
//         return b.createdDate.compareTo(a.createdDate);
//       }
//     });
//
//     return filtered;
//   }
//
//   Map<String, List<FoodCategoryModel>> getFoodCategoriesGroupedByDate() {
//     final filteredCategories = _getFilteredFoodCategories();
//     final Map<String, List<FoodCategoryModel>> grouped = {};
//
//     for (final category in filteredCategories) {
//       final dateKey = _formatDate(category.updatedDate?? category.createdDate);
//       grouped.putIfAbsent(dateKey, () => []).add(category);
//     }
//
//     final sortedEntries = grouped.entries.toList();
//
//     return Map.fromEntries(sortedEntries);
//   }
//
//   String _formatDate(DateTime date) {
//     const months = [
//       "Jan",
//       "Feb",
//       "Mar",
//       "Apr",
//       "May",
//       "Jun",
//       "Jul",
//       "Aug",
//       "Sep",
//       "Oct",
//       "Nov",
//       "Dec",
//     ];
//     final day = date.day;
//     final month = months[date.month - 1];
//     final year = date.year;
//     final time = date.hour;
//     final minute = date.minute;
//     final formatted = "$day $month $year";
//     // if (time > 0 || minute > 0) {
//     //   return "$formatted, $time:$minute";
//     // }
//
//     return "$formatted";
//   }
//
//   DateTime _parseDate(String date) {
//     final parts = date.split(" ");
//     const months = [
//       "Jan",
//       "Feb",
//       "Mar",
//       "Apr",
//       "May",
//       "Jun",
//       "Jul",
//       "Aug",
//       "Sep",
//       "Oct",
//       "Nov",
//       "Dec",
//     ];
//     final day = int.parse(parts[0]);
//     final month = months.indexOf(parts[1]) + 1;
//     final year = int.parse(parts[2]);
//     return DateTime(year, month, day);
//   }
//
//   Future<void> refreshData() async {
//     await fetchAllFoodCategories();
//   }
//
//   void clear() {
//     _foodCategories = [];
//     _errorMessage = null;
//     _successMessage = null;
//     clearFilters();
//     notifyListeners();
//   }
//
//   void resetMessages() {
//     _errorMessage = null;
//     _successMessage = null;
//     notifyListeners();
//   }
//
//   @override
//   void dispose() {
//     _debounceTimer?.cancel();
//     _searchController.dispose();
//     super.dispose();
//   }
// }
