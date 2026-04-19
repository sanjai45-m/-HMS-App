import 'dart:convert';
import 'dart:core';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/utils/constant.dart';
import '../../models/service_category/service_category_filter_request.dart';
import '../../models/service_category/service_category_model_response.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class ServiceCategoryProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  List<ServiceCategory> _serviceCategories = [];
  int _page = 1;
  int _limit = 10;
  int _totalPages = 1;
  int _totalCount = 0;

  String _searchTerm = '';
  String _selectedStatusFilter = "All Status";
  String _selectedOrderBy = 'serviceCategoryName';
  String _selectedOrder = 'asc';
  bool? _statusFilter;
  int? _branchId;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  List<ServiceCategory> get serviceCategories => _serviceCategories;
  int get page => _page;
  int get limit => _limit;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;
  String get searchTerm => _searchTerm;
  String get selectedStatusFilter => _selectedStatusFilter;
  String get selectedOrder => _selectedOrder;
  String get selectedOrderBy => _selectedOrderBy;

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

  void setBranchId(int? branchId) {
    _branchId = branchId;
    _page = 1;
    notifyListeners();
  }

  void setSorting(String orderBy, String order) {
    _selectedOrderBy = orderBy;
    _selectedOrder = order;
    _page = 1;
    notifyListeners();
  }

  Future<bool> fetchServiceCategories({bool loadMore = false,BuildContext? context}) async {
    if (!loadMore) {
      _page = 1;
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }

    _errorMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        return false;
      }
      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse("${BaseUrl.apiUrl}ServiceCategory/GetAllServiceCategoryWithPagination",);
      final filterMap = <String, dynamic>{};

      int? finalBranchId = _branchId;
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
      _branchId = finalBranchId;

      final paginationMap = ServiceCategoryPaginationRequest(page: _page, limit: _limit,).toJson();
      final isStatusFiltered = _selectedStatusFilter != "All Status";
      final isSearchActive = _searchTerm.isNotEmpty;
      final isCustomSorting = _selectedOrderBy != 'serviceCategoryName' || _selectedOrder != 'asc';

      if (isSearchActive && !isStatusFiltered && !isCustomSorting) {
        filterMap['searchTerm'] = _searchTerm;
      }
      else if (isStatusFiltered && !isSearchActive && !isCustomSorting) {
        filterMap['status'] = _statusFilter;
      }
      else if (isCustomSorting && !isSearchActive && !isStatusFiltered) {
        filterMap['orderBy'] = _selectedOrderBy;
        filterMap['order'] = _selectedOrder;
      }
      else if (isSearchActive || isStatusFiltered || isCustomSorting) {
        if (isSearchActive) {
          filterMap['searchTerm'] = _searchTerm;
        }

        if (isStatusFiltered) {
          filterMap['status'] = _statusFilter;
        }

        if (isCustomSorting) {
          filterMap['orderBy'] = _selectedOrderBy;
          filterMap['order'] = _selectedOrder;
        }
        if (finalBranchId != null) {
          filterMap['branchId'] = finalBranchId;
        }
      }
      else {}
      filterMap.removeWhere((key, value) => value == null);

      final requestBody = json.encode({"pagination": paginationMap, "filter": filterMap,});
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

        if (body['data'] != null) {
          final responseModel = ServiceCategoryResponse.fromJson(body);

          if (loadMore) {
            _serviceCategories.addAll(responseModel.data.service);
          } else {
            _serviceCategories = responseModel.data.service;
          }

          _totalPages = responseModel.data.pagination.totalPages;
          _totalCount = responseModel.data.pagination.total;

        } else {
          final body = json.decode(response.body);
          _errorMessage = body['message'] ?? "Failed to fetch service categories. Status: ${response.statusCode}";          return false;
        }
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage = body['message'] ?? "Failed to fetch service categories. Status: ${response.statusCode}";

        if (!loadMore) {
          _serviceCategories = [];
        }
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = 'Something went wrong. Please try again.';

      if (!loadMore) {
        _serviceCategories = [];
      }
      return false;
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> loadMoreServiceCategories() async {
    if (_page >= _totalPages || _isLoading || _isLoadingMore) {
      return false;
    }

    _page++;
    return await fetchServiceCategories(loadMore: true);
  }

  Future<void> refreshServiceCategories() async {
    _page = 1;
    await fetchServiceCategories();
  }

  void clearData() {
    _serviceCategories = [];
    _page = 1;
    _totalPages = 1;
    _totalCount = 0;
    _errorMessage = null;
    notifyListeners();
  }

  void resetFilters() {
    _searchTerm = '';
    _selectedStatusFilter = "All Status";
    _selectedOrderBy = 'serviceCategoryName';
    _selectedOrder = 'asc';
    _statusFilter = null;
    _branchId = null;
    _page = 1;
    notifyListeners();
  }

  void updateServiceCategory(ServiceCategory updatedCategory) {
    final index = _serviceCategories.indexWhere(
      (category) => category.serviceCategoryId == updatedCategory.serviceCategoryId,);

    if (index != -1) {
      _serviceCategories[index] = updatedCategory;
      notifyListeners();
    }
  }

  void addServiceCategory(ServiceCategory newCategory) {
    _serviceCategories.insert(0, newCategory);
    _totalCount++;
    notifyListeners();
  }

  void removeServiceCategory(int serviceCategoryId) {
    _serviceCategories.removeWhere(
      (category) => category.serviceCategoryId == serviceCategoryId,
    );
    _totalCount--;
    notifyListeners();
  }
}
