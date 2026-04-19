import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../models/addon/addon_model_with_pagination.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class AddonWithPaginationProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<AddOnModel> _addOns = [];
  int _page = 1;
  int _limit = 10;
  int _totalPages = 1;
  int _totalCount = 0;

  String _searchTerm = '';
  String _selectedStatusFilter = "All Status";
  String _selectedOrderBy = 'addOnName';
  String _selectedOrder = 'asc';
  bool? _statusFilter;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<AddOnModel> get addOns => _addOns;
  int get page => _page;
  int get limit => _limit;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;
  String get searchTerm => _searchTerm;
  String get selectedStatusFilter => _selectedStatusFilter;
  String get selectedOrderBy => _selectedOrderBy;
  String get selectedOrder => _selectedOrder;
  bool? get statusFilter => _statusFilter;

  // Setters for pagination
  void setPage(int newPage) {
    _page = newPage;
    notifyListeners();
  }

  void setLimit(int newLimit) {
    _limit = newLimit;
    _page = 1;
    notifyListeners();
  }

  // Setters for filters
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

  Future<bool> fetchAddOns({
    bool loadMore = false,
    BuildContext? context,
  }) async {
    print('--- Starting fetchAddOns ---');

    if (!loadMore) {
      _page = 1;
    }

    try {
      print('Step 1: Ensuring token validity...');
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        print('Token is not valid. Aborting fetch.');
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }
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
      final accessToken = await tokenService.storage.read(key: 'access_token');
      print('finalBranchId: $finalBranchId');

      print('Step 2: Setting loading state and preparing request...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}AddOn/GetAllAddOnByPagination");

      final request = GetAllAddOnsRequest(
        pagination: PageRequest(page: _page, limit: _limit),
        filter: AddOnFilterRequest(
          branchId: finalBranchId,
          getAll: false,
          search: _searchTerm,
          orderBy: _selectedOrderBy,
          order: _selectedOrder,
          status: _statusFilter,
        ),
      );
      print(request.toJson());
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
        debugPrint("--- Response Body: $body");
        final responseModel = GetAllAddOnsResponse.fromJson(body);

        if (loadMore) {
          // Append new addons for infinite scroll
          _addOns.addAll(responseModel.addOns);
        } else {
          // Replace addons for new search/filter
          _addOns = responseModel.addOns;
        }

        _totalPages = responseModel.paginationResponse.totalPages;
        _totalCount = responseModel.paginationResponse.total;
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to fetch addons. Status: ${response.statusCode}";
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

  Future<bool> loadMoreAddOns() async {
    if (_page >= _totalPages || _isLoading) {
      return false;
    }

    _page++;
    return await fetchAddOns(loadMore: true);
  }

  Future<void> refreshAddOns() async {
    _page = 1;
    await fetchAddOns();
  }

  List<AddOnModel> get activeAddOns {
    return _addOns.where((addOn) => addOn.status).toList();
  }

  void clearData() {
    _addOns = [];
    _page = 1;
    _totalPages = 1;
    _totalCount = 0;
    _errorMessage = null;
    notifyListeners();
  }

  // Reset filters
  void resetFilters() {
    _searchTerm = '';
    _selectedStatusFilter = "All Status";
    _selectedOrderBy = 'addOnName';
    _selectedOrder = 'asc';
    _statusFilter = null;
    _page = 1;
    notifyListeners();
  }
}
