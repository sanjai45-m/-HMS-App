// providers/package/package_provider.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/package/package_request_model.dart';
import '../../models/package/package_response_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class TouristPackageProviderWithPagination with ChangeNotifier {
  List<PackageModel> _packages = [];
  bool _isLoading = false;
  int _page = 1;
  Pagination? _pagination;
  String? _errorMessage;

  String _selectedStatus = "All Status";
  String? _searchQuery;
  String? _orderBy;
  String? _order;
  String? _fromDate;
  String? _toDate;

  List<PackageModel> get packages => _packages;
  bool get isLoading => _isLoading;
  bool get hasMore => _pagination == null || _page <= _pagination!.totalPages;
  String? get errorMessage => _errorMessage;
  String get selectedStatus => _selectedStatus;
  String? get orderBy => _orderBy;
  String? get order => _order;

  void setStatusFilter(String status) {
    _selectedStatus = status;
    _page = 1;
    _packages.clear();
    notifyListeners();
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    _page = 1;
    _packages.clear();
    notifyListeners();
  }

  void setSorting({required String? orderBy, required String? order}) {
    _orderBy = orderBy;
    _order = order;
    _page = 1;
    _pagination = null;
  }

  void setDateRange(String? fromDate, String? toDate) {
    _fromDate = fromDate;
    _toDate = toDate;
    _packages.clear();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Map<String, List<PackageModel>> getPackagesGroupedByDate() {
    final grouped = <String, List<PackageModel>>{};

    for (final package in _packages) {
      final date = package.date;
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(package);
    }

    return grouped;
  }

  Future<bool> fetchPackages(BuildContext context,{bool loadMore = false}) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    int? finalBranchId ;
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
    if (_isLoading) return false;

    if (!loadMore) {
      _page = 1;
      _packages.clear();
      _pagination = null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {

      final filter = PackageFilter(
        status: _selectedStatus == "All Status" ? null : (_selectedStatus == "Active"),
        search: _searchQuery,
        orderBy: _orderBy,
        order: _order,
        fromDate: _fromDate,
        toDate: _toDate,
        branchId: finalBranchId,
      );

      final request = PackageListRequest(
        pagination: PaginationRequest(page: _page, limit: 10,),
        filter: filter,
      );

      final url = Uri.parse("${BaseUrl.apiUrl}TouristPackage/GetAllPackagesByPagination",);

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
        if (responseBody['data'] == null) {
          _errorMessage = "Invalid response format: missing 'data' field";
          notifyListeners();
          return false;
        }

        try {
          final result = PackageListResponse.fromJson(responseBody);
          final newPackages = result.data.packages;

          _pagination = result.data.pagination;
          _packages.addAll(newPackages);
            _page++;

          notifyListeners();
          return true;
        } catch (parseError) {
          _errorMessage = "Failed to parse response: $parseError";
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch packages. Status: ${response.statusCode}";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshPackages(BuildContext context) async {
    _page = 1;
    _packages.clear();
    _pagination = null;
    notifyListeners();
    await fetchPackages(context);
  }

  void resetFilters() {
    _selectedStatus = "All Status";
    _searchQuery = null;
    _orderBy = null;
    _order = null;
    _fromDate = null;
    _toDate = null;
    _page = 1;
    _packages.clear();
    _pagination = null;
    notifyListeners();
  }
}
