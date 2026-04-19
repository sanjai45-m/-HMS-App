import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../models/amenity/amenity_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class AmenityProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<AmenityModel> _amenities = [];
  int _page = 1;
  int _limit = 10;
  int _totalPages = 1;
  int _totalCount = 0;

  // Filter states
  String _searchTerm = '';
  String _selectedStatusFilter = "All Status";
  String _selectedOrderBy = '';
  String _selectedOrder = '';
  bool? _statusFilter;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<AmenityModel> get amenities => _amenities;
  int get page => _page;
  int get limit => _limit;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;
  String get searchTerm => _searchTerm;
  String get selectedStatusFilter => _selectedStatusFilter;
  String get selectedOrderBy => _selectedOrderBy;
  String get selectedOrder => _selectedOrder;

  void setPage(int newPage) {
    _page = newPage;
    notifyListeners();
  }

  void setLimit(int newLimit) {
    _limit = newLimit;
    _page = 1;
    notifyListeners();
  }

  void setSearchTerm(String term) {
    _searchTerm = term;
    _page = 1;
    notifyListeners();
  }

  void setStatusFilter(String status) {
    _selectedStatusFilter = status;

    if (status == "Active") {
      _statusFilter = true;
    } else if (status == "Inactive") {
      _statusFilter = false;
    } else {
      _statusFilter = null;
    }

    _page = 1;
    notifyListeners();
  }

  void setSorting(String orderBy, String order) {
    _selectedOrderBy = orderBy;
    _selectedOrder = order;
    _page = 1;
    notifyListeners();
  }

  Future<bool> fetchAmenities({bool loadMore = false,BuildContext? context}) async {

    if (!loadMore) {
      _page = 1;
    }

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
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Amenity/GetAllAmenitiesWithPAgination",);

      final request = GetAllAmenitiesRequest(
        pagination: PageRequest(
          page: _page,
          limit: _limit,
        ),
        filter: AmenityFilterRequest(
          status: _statusFilter,
          searchTerm: _searchTerm,
          orderBy: _selectedOrderBy,
          order: _selectedOrder,
          getAll: false,
        ),
      );

      final requestBody = json.encode(request.toJson());
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final responseModel = GetAllAmenitiesResponse.fromJson(body);

        if (loadMore) {
          _amenities.addAll(responseModel.amenities);
        } else {
          _amenities = responseModel.amenities;
        }

        _totalPages = responseModel.paginationResponse.totalPages;
        _totalCount = responseModel.paginationResponse.total;

        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage = body['message'] ?? "Failed to fetch amenities. Status: ${response.statusCode}";
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loadMoreAmenities() async {
    if (_page >= _totalPages || _isLoading) {
      return false;
    }

    _page++;
    return await fetchAmenities(loadMore: true);
  }

  Future<void> refreshAmenities() async {
    _page = 1;
    await fetchAmenities();
  }

  List<String> getUniqueCategories() {
    final categories = <String>{'All Categories'};
    return categories.toList();
  }

  void clearData() {
    _amenities = [];
    _page = 1;
    _totalPages = 1;
    _totalCount = 0;
    _errorMessage = null;
    notifyListeners();
  }

  void resetFilters() {
    _searchTerm = '';
    _selectedStatusFilter = "All Status";
    _selectedOrderBy = 'name';
    _selectedOrder = 'asc';
    _statusFilter = null;
    _page = 1;
    notifyListeners();
  }
}
