import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundry_vendor/laundry_vendor_request_model.dart';
import '../../models/laundry_vendor/laundry_vendor_response_model.dart';
import '../login/refresh_token_provider.dart';

class LaundryVendorProvider with ChangeNotifier {
  List<LaundryVendorItem> _activeVendors = [];
  List<LaundryVendorItem> _inactiveVendors = [];
  List<LaundryVendorItem> _allStatusVendors = [];

  Pagination? _activePagination;
  Pagination? _inactivePagination;
  Pagination? _allStatusPagination;

  int _activePage = 1;
  int _inactivePage = 1;
  int _allStatusPage = 1;

  bool _isActiveLoading = false;
  bool _isInactiveLoading = false;
  bool _isAllStatusLoading = false;
  String? _errorMessage;

  String? _activeOrderBy, _activeOrder;
  String? _inactiveOrderBy, _inactiveOrder;
  String? _allStatusOrderBy, _allStatusOrder;

  String? _searchTerm;

  List<LaundryVendorItem> get activeVendors => _activeVendors;
  List<LaundryVendorItem> get inactiveVendors => _inactiveVendors;
  List<LaundryVendorItem> get allStatusVendors => _allStatusVendors;

  bool get isActiveLoading => _isActiveLoading;
  bool get isInactiveLoading => _isInactiveLoading;
  bool get isAllStatusLoading => _isAllStatusLoading;
  String? get errorMessage => _errorMessage;

  String? get activeOrderBy => _activeOrderBy;
  String? get activeOrder => _activeOrder;
  String? get inactiveOrderBy => _inactiveOrderBy;
  String? get inactiveOrder => _inactiveOrder;
  String? get allStatusOrderBy => _allStatusOrderBy;
  String? get allStatusOrder => _allStatusOrder;
  String? get searchTerm => _searchTerm;

  bool get hasMoreActive =>
      _activePagination != null &&
      _activePage <= (_activePagination?.totalPages ?? 0);
  bool get hasMoreInactive =>
      _inactivePagination != null &&
      _inactivePage <= (_inactivePagination?.totalPages ?? 0);
  bool get hasMoreAllStatus =>
      _allStatusPagination != null &&
      _allStatusPage <= (_allStatusPagination?.totalPages ?? 0);

  void setActiveSorting({required String orderBy, required String order}) {
    if (_activeOrderBy != orderBy || _activeOrder != order) {
      _activeOrderBy = orderBy;
      _activeOrder = order;
      _activeVendors.clear();
      _activePage = 1;
      _activePagination = null;
      notifyListeners();
    }
  }

  void setInactiveSorting({required String orderBy, required String order}) {
    if (_inactiveOrderBy != orderBy || _inactiveOrder != order) {
      _inactiveOrderBy = orderBy;
      _inactiveOrder = order;
      _inactiveVendors.clear();
      _inactivePage = 1;
      _inactivePagination = null;
      notifyListeners();
    }
  }

  void setAllStatusSorting({required String orderBy, required String order}) {
    if (_allStatusOrderBy != orderBy || _allStatusOrder != order) {
      _allStatusOrderBy = orderBy;
      _allStatusOrder = order;
      _allStatusVendors.clear();
      _allStatusPage = 1;
      _allStatusPagination = null;
      notifyListeners();
    }
  }

  void setSearchTerm(String? searchTerm) {
    _searchTerm = searchTerm;
    notifyListeners();
  }

  void clearFilters() {
    _searchTerm = null;
    notifyListeners();
  }

  void resetData() {
    _activeVendors.clear();
    _inactiveVendors.clear();
    _allStatusVendors.clear();

    _activePage = 1;
    _inactivePage = 1;
    _allStatusPage = 1;

    _activePagination = null;
    _inactivePagination = null;
    _allStatusPagination = null;

    notifyListeners();
  }

  Future<bool> fetchLaundryVendors({
    required String statusType,
    bool loadMore = false,
    String? searchTerm,
  }) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    if ((statusType == "active" && _isActiveLoading) ||
        (statusType == "inactive" && _isInactiveLoading) ||
        (statusType == "all" && _isAllStatusLoading)) {
      return false;
    }

    if (!loadMore) {
      switch (statusType) {
        case "active":
          if (_activeVendors.isEmpty) {
            _activePage = 1;
            _activePagination = null;
          }
          break;
        case "inactive":
          if (_inactiveVendors.isEmpty) {
            _inactivePage = 1;
            _inactivePagination = null;
          }
          break;
        case "all":
          if (_allStatusVendors.isEmpty) {
            _allStatusPage = 1;
            _allStatusPagination = null;
          }
          break;
      }
    }

    switch (statusType) {
      case "active":
        _isActiveLoading = true;
        break;
      case "inactive":
        _isInactiveLoading = true;
        break;
      case "all":
        _isAllStatusLoading = true;
        break;
    }

    _errorMessage = null;
    notifyListeners();

    try {
      int currentPage;
      String? orderBy;
      String? order;

      switch (statusType) {
        case "active":
          currentPage = _activePage;
          orderBy = _activeOrderBy;
          order = _activeOrder;
          break;
        case "inactive":
          currentPage = _inactivePage;
          orderBy = _inactiveOrderBy;
          order = _inactiveOrder;
          break;
        case "all":
          currentPage = _allStatusPage;
          orderBy = _allStatusOrderBy;
          order = _allStatusOrder;
          break;
        default:
          currentPage = 1;
      }

      final request = LaundryVendorRequest(
        pagination: PaginationRequest(page: currentPage, limit: 10),
        filter: FilterRequest(
          status: statusType == "all" ? null : (statusType == "active"),
          search: searchTerm ?? _searchTerm,
          orderBy: orderBy,
          order: order,
          getAll: false,
        ),
      );

      final url = Uri.parse("${BaseUrl.apiUrl}LaundryVendor/GetAllLaundryVendors",);

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        final result = LaundryVendorResponse.fromJson(responseBody);

        switch (statusType) {
          case "active":
            if (loadMore) {
              _activeVendors.addAll(result.data.data);
            } else {
              _activeVendors = result.data.data;
            }
            _activePagination = result.data.pagination;
            _activePage = currentPage + 1;
            break;
          case "inactive":
            if (loadMore) {
              _inactiveVendors.addAll(result.data.data);
            } else {
              _inactiveVendors = result.data.data;
            }
            _inactivePagination = result.data.pagination;
            _inactivePage = currentPage + 1;
            break;
          case "all":
            if (loadMore) {
              _allStatusVendors.addAll(result.data.data);
            } else {
              _allStatusVendors = result.data.data;
            }
            _allStatusPagination = result.data.pagination;
            _allStatusPage = currentPage + 1;
            break;
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage =
            responseBody['message'] ?? "Failed to fetch laundry vendors.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isActiveLoading = false;
      _isInactiveLoading = false;
      _isAllStatusLoading = false;
      notifyListeners();
    }
  }

  List<LaundryVendorItem> getDisplayVendors(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return _activeVendors;
      case "Inactive":
        return _inactiveVendors;
      default:
        return _allStatusVendors;
    }
  }

  bool isLoadingForFilter(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return _isActiveLoading;
      case "Inactive":
        return _isInactiveLoading;
      default:
        return _isAllStatusLoading;
    }
  }

  bool hasMoreForFilter(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return hasMoreActive;
      case "Inactive":
        return hasMoreInactive;
      default:
        return hasMoreAllStatus;
    }
  }

  Future<void> loadMoreForFilter(String currentStatusFilter) async {
    if (isLoadingForFilter(currentStatusFilter) ||
        !hasMoreForFilter(currentStatusFilter)) {
      return;
    }

    await fetchLaundryVendors(
      statusType: _getStatusTypeFromFilter(currentStatusFilter),
      loadMore: true,
    );
  }

  String _getStatusTypeFromFilter(String filter) {
    switch (filter) {
      case "Active":
        return "active";
      case "Inactive":
        return "inactive";
      case "By Status":
        return "all";
      default:
        return "all";
    }
  }

  void clearStatusFilter() {
    _activeVendors.clear();
    _inactiveVendors.clear();
    _activePage = 1;
    _inactivePage = 1;
    _activePagination = null;
    _inactivePagination = null;
    notifyListeners();
  }
}
