import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/restaurant_model/get_all_restaurant_response_model.dart';
import 'package:hms_backoffice/models/restaurant_model/get_restaurant_model.dart';
import 'package:hms_backoffice/providers/branch/selected_branch_provider.dart';
import 'package:hms_backoffice/providers/login/refresh_token_provider.dart';
import 'package:hms_backoffice/views/restaurant/restaurant_model.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

class RestaurantManagementController extends ChangeNotifier {
  String? selectedStatus;
  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  Timer? debounceTimer;
  final bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  String? _fromDate;
  String? _toDate;
  String? selectedOrderBy = "createdDate";
  String? selectedOrder = "desc";

  bool isInitialLoading = true;
  bool isLoadMore = false;
  bool hasMore = true;
  int currentPage = 1;
  int limit = 10;
  final ScrollController scrollController = ScrollController();

  List<Map<String, dynamic>> allRestaurants = [];
  List<Map<String, dynamic>> displayRestaurants = [];
  int? _branchId;

  int? get branchId => _branchId;

  void setBranchId(int? id) {
    _branchId = id;
    currentPage = 1;
    hasMore = true;
    loadInitialData();
  }

  final String baseUrl = BaseUrl.apiUrl;
  final String restaurantEndpoint = 'Restaurant/GetAllRestaurantsWithDetails';
  BuildContext? _context;

  void init(RestaurantModel? newRestaurant, BuildContext context) {
    _context = context;
    _setupSearchListener();
    _setupScrollListener();
    _insertNewRestaurantIfAny(newRestaurant);
    loadInitialData();
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
              scrollController.position.maxScrollExtent &&
          !isLoadMore &&
          hasMore) {
        loadMoreData();
      }
    });
  }

  void _insertNewRestaurantIfAny(RestaurantModel? r) {
    if (r == null) return;

    String dateKey = "";
    if (r.createdOn != null && r.createdOn!.isNotEmpty) {
      try {
        final createdDate = DateTime.parse(r.createdOn!);
        dateKey = _formatDateKey(createdDate);
      } catch (e) {
        dateKey = _formatDateKey(DateTime.now());
      }
    } else {
      dateKey = _formatDateKey(DateTime.now());
    }

    final map = <String, dynamic>{
      "name": r.name,
      "category": r.category,
      "service": r.service,
      "days": r.days,
      "image": r.image,
      "status": r.status,
      "openTime": r.openTime ?? '',
      "closeTime": r.closeTime ?? '',
      "date": dateKey,
      "isNewlyAdded": true,
    };

    allRestaurants.insert(0, map);
    displayRestaurants = List.from(allRestaurants);
    notifyListeners();
  }

  Future<void> loadInitialData() async {
    if (_context == null) return;
    isInitialLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final branchId = await _getBranchId();
      final request = GetRestaurantModel(
        paginationRequest: PaginationRequest(page: 1, limit: limit),
        restaurantfilter: Restaurantfilter(
          branchId: branchId,
          searchTerm: searchController.text.isEmpty
              ? null
              : searchController.text,
          status: getStatusFilter(),
          orderBy: selectedOrderBy ?? "createdDate",
          order: selectedOrder ?? "desc",
          getAll: false,
        ),
      );

      print('${request.toJson()}');
      final response = await _callApi(request);

      if (response.restaurants != null) {
        final List<Map<String, dynamic>> newRestaurants = [];

        final newlyAdded = allRestaurants
            .where((r) => r["isNewlyAdded"] == true)
            .toList();

        final apiRestaurants = _convertApiResponseToUiFormat(
          response.restaurants!,
        );

        newRestaurants.addAll(apiRestaurants);

        newRestaurants.insertAll(0, newlyAdded);

        allRestaurants.clear();
        allRestaurants.addAll(newRestaurants);
        displayRestaurants = allRestaurants;

        hasMore =
            (response.paginationResponse?.page ?? 0) <
            (response.paginationResponse?.totalPages ?? 1);
        currentPage = 1;
      }
    } catch (e) {
      _errorMessage = 'Failed to load restaurants: $e';
    } finally {
      isInitialLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreData() async {
    if (_context == null || isLoadMore || !hasMore) return;

    isLoadMore = true;
    notifyListeners();

    try {
      final branchId = await _getBranchId();
      final nextPage = currentPage + 1;
      final request = GetRestaurantModel(
        paginationRequest: PaginationRequest(page: nextPage, limit: limit),
        restaurantfilter: Restaurantfilter(
          branchId: branchId,
          searchTerm: searchController.text.isEmpty
              ? null
              : searchController.text,
          status: getStatusFilter(),
          orderBy: selectedOrderBy ?? "createdDate",
          order: selectedOrder ?? "desc",
          getAll: false,
        ),
      );

      final response = await _callApi(request);

      if (response.restaurants != null && response.restaurants!.isNotEmpty) {
        final newRestaurants = _convertApiResponseToUiFormat(
          response.restaurants!,
        );

        allRestaurants.addAll(newRestaurants);
        displayRestaurants = allRestaurants;

        hasMore =
            (response.paginationResponse?.page ?? 0) <
            (response.paginationResponse?.totalPages ?? 1);
        currentPage = nextPage;
      } else {
        hasMore = false;
      }
    } catch (e) {
      _errorMessage = 'Failed to load more restaurants: $e';
    } finally {
      isLoadMore = false;
      notifyListeners();
    }
  }

  void refreshData() async {
    currentPage = 1;
    hasMore = true;

    final newlyAdded = allRestaurants
        .where((r) => r["isNewlyAdded"] == true)
        .toList();

    await loadInitialData();

    if (newlyAdded.isNotEmpty) {
      for (var item in newlyAdded) {
        if (!allRestaurants.any(
          (r) => r["name"] == item["name"] && r["isNewlyAdded"] == true,
        )) {
          allRestaurants.insert(0, item);
        }
      }
      displayRestaurants = allRestaurants;
      notifyListeners();
    }
  }

  String _formatDateKey(DateTime date) {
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
    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    final year = date.year;
    return "$day $month $year";
  }

  void _setupSearchListener() {
    searchController.addListener(() {
      if (searchController.text.trim().isNotEmpty) {
        _debounceSearch();
      } else {
        debounceTimer?.cancel();
        currentPage = 1;
        hasMore = true;
        loadInitialData();
      }
    });
  }

  void _debounceSearch() {
    debounceTimer?.cancel();
    debounceTimer = Timer(const Duration(milliseconds: 450), () {
      currentPage = 1;
      hasMore = true;
      loadInitialData();
    });
  }

  void toggleSearch() {
    isSearching = !isSearching;

    if (isSearching) {
      searchFocusNode.requestFocus();
    } else {
      searchController.clear();
      searchFocusNode.unfocus();
      currentPage = 1;
      hasMore = true;
      loadInitialData();
    }
    notifyListeners();
  }

  void applyAllFilters() {
    currentPage = 1;
    hasMore = true;
    loadInitialData();
  }

  void _sortByDate(List<Map<String, String>> items) {
    items.sort(
      (a, b) => _parseDate(a["date"]!).compareTo(_parseDate(b["date"]!)),
    );

    if (selectedOrder == "desc") {
      items = items.reversed.toList();
    }

    displayRestaurants = items;
  }

  void _sortByName(List<Map<String, String>> items) {
    items.sort(
      (a, b) => (a["name"] ?? "").toLowerCase().compareTo(
        (b["name"] ?? "").toLowerCase(),
      ),
    );

    if (selectedOrder == "desc") {
      items = items.reversed.toList();
    }

    displayRestaurants = items;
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

  void updateSorting(String? orderBy, String? order) {
    if (orderBy == 'createdDate') {
      selectedOrderBy = 'createdDate';
    } else if (orderBy == 'restaurantName') {
      selectedOrderBy = 'restaurantName';
    } else {
      selectedOrderBy = orderBy;
    }

    selectedOrder = order ?? 'asc';

    currentPage = 1;
    hasMore = true;
    loadInitialData();
  }

  void updateStatus(String? status) {
    selectedStatus = status;
    applyAllFilters();
  }

  Map<String, List<Map<String, dynamic>>> getGroupedRestaurants() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final restaurant in displayRestaurants) {
      String dateKey = restaurant["date"] ?? "";

      if (restaurant["createdDate"] != null) {
        try {
          DateTime dateTime = DateTime.parse(restaurant["createdDate"]);
          dateKey = _formatDateKey(dateTime);
        } catch (e) {
          dateKey = "Unknown Date";
        }
      }

      grouped.putIfAbsent(dateKey, () => []).add(restaurant);
    }

    return grouped;
  }

  Future<RestaurantApiResponse> _callApi(GetRestaurantModel request) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        throw Exception('Session expired. Please log in again.');
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse("$baseUrl$restaurantEndpoint");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);

        return RestaurantApiResponse.fromJson(body);
      } else {
        throw Exception('Failed to load restaurants: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load restaurants: $e');
    }
  }

  bool? getStatusFilter() {
    if (selectedStatus == 'Active') return true;
    if (selectedStatus == 'Inactive') return false;
    return null;
  }

  List<Map<String, dynamic>> _convertApiResponseToUiFormat(
    List<Restaurants> restaurants,
  ) {
    return restaurants.map((restaurant) {
      String category = 'Restaurant';
      if (restaurant.restaurantTypes != null &&
          restaurant.restaurantTypes!.isNotEmpty) {
        category = restaurant.restaurantTypes!.first.typeName ?? 'Restaurant';
      }

      String operatingDays = "";
      if (restaurant.operatingDays != null &&
          restaurant.operatingDays!.isNotEmpty) {
        final dayShortNames = restaurant.operatingDays!
            .where((day) => day.status == true)
            .map((day) => day.shortName ?? "")
            .where((shortName) => shortName.isNotEmpty)
            .toList();
        if (dayShortNames.isNotEmpty) {
          operatingDays = dayShortNames.join(" ");
        }
      }

      String service = "";
      if (restaurant.hasRoomService == true) {
        service = "Room service Available";
      }

      String image = "assets/images/sample.png";
      if (restaurant.images != null && restaurant.images!.isNotEmpty) {
        final firstImage = restaurant.images!.first;
        if (firstImage is Map<String, dynamic>) {
          final imageUrl =
              firstImage["imageUrl"]?.toString() ??
              firstImage["url"]?.toString() ??
              firstImage["image"]?.toString();
          if (imageUrl != null && imageUrl.isNotEmpty) {
            image = imageUrl;
          }
        } else if (firstImage is String) {
          image = firstImage;
        }
      }

      String groupDate = "";
      if (restaurant.createdon != null && restaurant.createdon!.isNotEmpty) {
        try {
          DateTime createdDate = DateTime.parse(restaurant.createdon!);
          groupDate = _formatDateKey(createdDate);
        } catch (e) {
          groupDate = "Unknown Date";
        }
      } else {
        groupDate = "";
      }

      return {
        "name": restaurant.restaurantName ?? "",
        "category": category,
        "date": groupDate,
        "service": service,
        "days": operatingDays,
        "image": image,
        "status": restaurant.status ?? false,
        "openTime": restaurant.openingTime ?? "",
        "closeTime": restaurant.closingTime ?? "",
        "createdDate": restaurant.createdon,
        "updatedDate": restaurant.updatedon,
        "restaurantId": restaurant.restaurantId?.toString() ?? "",
        "branchName": restaurant.branchName ?? "",
        "mobileNumber": restaurant.mobileNumber,
        "email": restaurant.email,
        "description": restaurant.description,
        "hasRoomService": restaurant.hasRoomService ?? false,
        "hasBuffet": restaurant.hasBuffet ?? false,
        "breakfastStart": restaurant.breakfastStart,
        "breakfastEnd": restaurant.breakfastEnd,
        "lunchStart": restaurant.lunchStart,
        "lunchEnd": restaurant.lunchEnd,
        "dinnerStart": restaurant.dinnerStart,
        "dinnerEnd": restaurant.dinnerEnd,
        "buffetStart": restaurant.buffetStart,
        "buffetEnd": restaurant.buffetEnd,
        "restaurantTypes": restaurant.restaurantTypes,
        "cuisines": restaurant.cuisines,
        "operatingDays": restaurant.operatingDays,
        "amenities": restaurant.amenities,
        "images": restaurant.images,
        "isNewlyAdded": false,
      };
    }).toList();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    debounceTimer?.cancel();
    searchController.dispose();
    searchFocusNode.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<int?> _getBranchId() async {
    int? finalBranchId = _branchId;

    if (_context != null) {
      try {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          _context!,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          final parsed = int.tryParse(
            selectedBranchProvider.selectedBranchId ?? '',
          );
          if (parsed != null) {
            finalBranchId = parsed;
          }
        }
      } catch (e) {}
    }

    return finalBranchId;
  }
}
