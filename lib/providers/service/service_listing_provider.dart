import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../models/service/get_service_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class ServiceListingProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<ServiceModel> _services = [];
  int _currentPage = 1;
  int _itemsPerPage = 10;
  int _totalPagesCount = 1;
  int _totalItemsCount = 0;

  // Filter states
  String _searchQuery = '';
  String _selectedStatusFilter = "All Status";
  String _selectedCategoryFilter = "All Categories";
  String _selectedSortField = 'serviceName';
  String _selectedSortDirection = 'desc';
  bool? _statusFilterValue;
  int? _selectedCategoryId;
  DateTime? _startDateFilter;
  DateTime? _endDateFilter;

  // Lists for dropdowns
  List<String> _availableCategories = ["All Categories"];
  List<String> _availableStatuses = ["All Status", "Active", "Inactive"];
  Map<String, int> _categoryNameToIdMap = {};

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<ServiceModel> get services => _services;
  int get currentPage => _currentPage;
  int get itemsPerPage => _itemsPerPage;
  int get totalPagesCount => _totalPagesCount;
  int get totalItemsCount => _totalItemsCount;
  String get searchQuery => _searchQuery;
  String get selectedStatusFilter => _selectedStatusFilter;
  String get selectedCategoryFilter => _selectedCategoryFilter;
  String get selectedSortField => _selectedSortField;
  String get selectedSortDirection => _selectedSortDirection;
  int? get selectedCategoryId => _selectedCategoryId;
  DateTime? get startDateFilter => _startDateFilter;
  DateTime? get endDateFilter => _endDateFilter;
  List<String> get availableCategories => _availableCategories;
  List<String> get availableStatuses => _availableStatuses;
  int? _branchId;

  int? get branchId => _branchId;

  void setBranchId(int? id) {
    _branchId = id;
    _currentPage = 1;
    notifyListeners();
  }

  Future<bool> fetchServices({bool loadMore = false, BuildContext? context}) async {
    if (!loadMore) {
      _currentPage = 1;
      _services.clear();
    }

    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final tokenHandler = TokenService();
      final isTokenValid = await tokenHandler.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenHandler.storage.read(key: 'access_token');

      int? finalBranchId = _branchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId = int.tryParse(selectedBranchProvider.selectedBranchId ?? '');
        }
      }
      _branchId = finalBranchId;

      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Service/GetAllServicesByPagination"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(_buildRequestBody(finalBranchId)),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        final getServiceModel = GetServiceModel.fromJson(responseData);
        final serviceData = getServiceModel.data;

        if (loadMore) {
          _services.addAll(serviceData.services);
        } else {
          _services = serviceData.services;
        }

        _extractCategoriesFromServices();
        _updatePagination(serviceData.pagination);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _handleErrorResponse(response);
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (error) {
      _errorMessage = 'Network error occurred. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Map<String, dynamic> _buildRequestBody(int? branchId) {
    final requestBody = {
      "pagination": {"page": _currentPage, "limit": _itemsPerPage},
      "filter": {
        "search": _searchQuery.isNotEmpty ? _searchQuery : null,
        "status": _statusFilterValue,
        "fromDate": _startDateFilter?.toIso8601String(),
        "toDate": _endDateFilter?.toIso8601String(),
        "orderBy": _selectedSortField,
        "order": _selectedSortDirection,
      },
    };
    print('The request filter body is ${requestBody}');

    // Apply category filtering
    if (_selectedCategoryFilter != "All Categories" &&
        _selectedCategoryId != null) {
      requestBody['filter']!['serviceCategoryId'] = _selectedCategoryId;
    }
    if (branchId != null) {
      requestBody['filter']!['branchId'] = branchId;
    }

    requestBody['filter']?.removeWhere((key, value) => value == null);
    return requestBody;
  }

  void _updatePagination(ServicePagination pagination) {
    _totalPagesCount = pagination.totalPages;
    _totalItemsCount = pagination.total;
    _currentPage++;
  }

  void _handleErrorResponse(http.Response response) {
    try {
      final responseData = json.decode(response.body);
      _errorMessage =
          responseData['message'] ??
          responseData['error'] ??
          "Failed to fetch services. Status: ${response.statusCode}";
    } catch (e) {
      _errorMessage =
          "Failed to fetch services. Status: ${response.statusCode}";
    }
  }

  // Filter methods
  void updateSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    notifyListeners();
  }

  void updateStatusFilter(String status) {
    _selectedStatusFilter = status;
    _statusFilterValue = status == "Active"
        ? true
        : status == "Inactive"
        ? false
        : null;
    _currentPage = 1;
    notifyListeners();
  }

  void updateCategoryFilter(String category) {
    _selectedCategoryFilter = category;
    _selectedCategoryId = category == "All Categories"
        ? null
        : _categoryNameToIdMap[category];
    _currentPage = 1;
    notifyListeners();
  }

  void updateSorting(String orderBy, String order) {
    _selectedSortField = orderBy;
    _selectedSortDirection = order;
    _currentPage = 1;
    notifyListeners();
  }

  void _extractCategoriesFromServices() {
    final categories = <String>{..._availableCategories};

    for (final service in _services) {
      if (service.serviceCategoryName.isNotEmpty) {
        categories.add(service.serviceCategoryName);
        _categoryNameToIdMap[service.serviceCategoryName] =
            service.serviceCategoryId;
      }
    }

    _availableCategories = categories.toList();
  }

  Future<bool> deleteService(int serviceId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final tokenHandler = TokenService();
      final accessToken = await tokenHandler.storage.read(key: 'access_token');

      final response = await http.delete(
        Uri.parse("${BaseUrl.apiUrl}Service/DeleteService/$serviceId"),
        headers: {"Authorization": "Bearer $accessToken"},
      );

      if (response.statusCode == 200) {
        _services.removeWhere((service) => service.serviceId == serviceId);
        _successMessage = "Service deleted successfully";
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Failed to delete service";
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (error) {
      _errorMessage = "Error deleting service";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void resetAllFilters() {
    _searchQuery = '';
    _selectedStatusFilter = "All Status";
    _selectedCategoryFilter = "All Categories";
    _selectedSortField = 'serviceName';
    _selectedSortDirection = 'asc';
    _statusFilterValue = null;
    _selectedCategoryId = null;
    _startDateFilter = null;
    _endDateFilter = null;
    _currentPage = 1;
    notifyListeners();
  }

  bool get areFiltersActive {
    return _searchQuery.isNotEmpty ||
        _selectedStatusFilter != "All Status" ||
        _selectedCategoryFilter != "All Categories" ||
        _startDateFilter != null ||
        _endDateFilter != null;
  }
}
