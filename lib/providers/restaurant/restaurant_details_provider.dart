import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/restaurant/restaurant_details_model.dart';
import '../../models/restaurant/restaurant_details_request_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class RestaurantDetailsProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<RestaurantDetailsModel> _restaurants = [];
  int? _selectedRestaurantId;

  bool _statusFilter = true;
  String? _searchTerm;
  String? _orderBy;
  String? _order;
  bool _getAll = true;
  int _currentPage = 1;
  int _pageLimit = 10;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<RestaurantDetailsModel> get restaurants => _restaurants;
  int? get selectedRestaurantId => _selectedRestaurantId;

  bool get statusFilter => _statusFilter;
  String? get searchTerm => _searchTerm;
  int get currentPage => _currentPage;
  int get pageLimit => _pageLimit;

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

  void setStatusFilter(bool status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setSearchTerm(String? term) {
    _searchTerm = term?.isEmpty ?? true ? null : term;
    notifyListeners();
  }

  void setOrderBy(String? orderBy) {
    _orderBy = orderBy;
    notifyListeners();
  }

  Future<bool> fetchAllAndSelectFirst({BuildContext? context}) async {
    bool success = await fetchAllRestaurantDetails(context: context);
    if (success && _restaurants.isNotEmpty) {
      _selectedRestaurantId = _restaurants.last.restaurantId;
      notifyListeners();
    }
    return success;
  }

  void setOrder(String? order) {
    _order = order;
    notifyListeners();
  }

  void setGetAll(bool getAll) {
    _getAll = getAll;
    notifyListeners();
  }

  void setPage(int page) {
    _currentPage = page;
    notifyListeners();
  }

  void setPageLimit(int limit) {
    _pageLimit = limit;
    notifyListeners();
  }

  void resetFilters() {
    _statusFilter = true;
    _searchTerm = null;
    _orderBy = null;
    _order = null;
    _getAll = true;
    _currentPage = 1;
    _pageLimit = 10;
    notifyListeners();
  }

  Future<bool> fetchAllRestaurantDetails({BuildContext? context, String? branchId}) async {
    String? branchId;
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

      int? finalBranchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId = int.tryParse(
            selectedBranchProvider.selectedBranchId ?? '',
          );
        }
      }

      final uri = Uri.parse("${BaseUrl.apiUrl}Restaurant/GetAllRestaurantsWithDetails",);

      final request = RestaurantDetailsRequest(
        paginationRequest: PaginationRequest(
          page: _currentPage,
          limit: _pageLimit,
        ),
        restaurantfilter: RestaurantFilter(
          branchId: finalBranchId,
          status: _statusFilter,
          searchTerm: _searchTerm,
          fromDate: null,
          toDate: null,
          orderBy: _orderBy,
          order: _order,
          getAll: _getAll,
        ),
      );

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );
      print("finalBranchId is $finalBranchId");

      print("request body is ${request.toJson()}");
      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body is Map && body['restaurants'] != null) {
          _restaurants = (body['restaurants'] as List)
              .map((item) => RestaurantDetailsModel.fromJson(item))
              .toList();
        } else {
          _restaurants = [];
        }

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
    }
  }

  Future<bool> refreshData({BuildContext? context}) {
    return fetchAllRestaurantDetails(context: context);
  }

  void setSelectedRestaurantId(int? id) {
    _selectedRestaurantId = id;
    notifyListeners();
  }

  Map<String, int> getRestaurantNameIdMap() {
    final map = <String, int>{};
    for (final restaurant in _restaurants) {
      if (restaurant.restaurantName.isNotEmpty) {
        map[restaurant.restaurantName] = restaurant.restaurantId;
      }
    }
    return map;
  }

  void clear() {
    _restaurants = [];
    _selectedRestaurantId = null;
    _errorMessage = null;
    _successMessage = null;
    resetFilters();
    notifyListeners();
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
