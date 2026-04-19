import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../models/tax/tax_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class TaxProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<TaxModel> _taxes = [];
  int _page = 1;
  int _limit = 10;
  int _totalPages = 1;
  int _totalCount = 0;

  String _searchTerm = '';
  String _selectedStatusFilter = "All Status";
  String _selectedOrderBy = 'taxName';
  String _selectedOrder = 'asc';
  bool? _statusFilter;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  List<TaxModel> get taxes => _taxes;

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

  void setSearchTerm(String term, BuildContext context) {
    _searchTerm = term;
    _page = 1;
    notifyListeners();
    fetchTaxes(context: context);
  }

  void searchTaxes(String query, BuildContext context) {
    _searchTerm = query;
    _page = 1;
    fetchTaxes(context: context);
  }

  void setLimit(int newLimit) {
    _limit = newLimit;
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

  void clearSorting() {
    _selectedOrderBy = '';
    _selectedOrder = 'asc';
    notifyListeners();
  }

  Future<bool> fetchTaxes({
    bool getAll = false,
    bool loadMore = false,
    String? orderby,
    String? order,
    BuildContext? context,
  }) async {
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

      final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
        context!,
        listen: false,
      );
      final url = Uri.parse("${BaseUrl.apiUrl}Tax/GetAllTaxWithPagination");

      final request = GetAllTaxesRequest(
        paginationRequest: PageRequest(page: _page, limit: _limit),
        taxfilter: TaxFilterRequest(
          status: _statusFilter,
          searchTerm: _searchTerm,
          orderBy: orderby ?? '',
          order: order ?? '',
          branchId: 1,
          getAll: false ?? getAll,
        ),
      );
      print('Tax Request: ${request.toJson()}');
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
        print('Tax Response: $body');
        final responseModel = GetAllTaxesResponse.fromJson(body);

        if (loadMore) {
          _taxes.addAll(responseModel.taxes);
        } else {
          _taxes = responseModel.taxes;
        }
        _totalPages = responseModel.paginationResponse.totalPages;
        _totalCount = responseModel.paginationResponse.total;
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            "Failed to fetch taxes. Status: ${response.statusCode}";
        return false;
      }
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loadMoreTaxes() async {
    if (_page >= _totalPages || _isLoading) {
      return false;
    }

    _page++;
    return await fetchTaxes(loadMore: true);
  }

  Future<void> refreshTaxes() async {
    _page = 1;
    await fetchTaxes();
  }

  List<TaxModel> get activeTaxes {
    return _taxes.where((tax) => tax.status).toList();
  }

  void clearData() {
    _taxes = [];
    _page = 1;
    _totalPages = 1;
    _totalCount = 0;
    _errorMessage = null;
    notifyListeners();
  }

  void resetFilters() {
    _searchTerm = '';
    _selectedStatusFilter = "All Status";
    _selectedOrderBy = 'taxName';
    _selectedOrder = 'asc';
    _statusFilter = null;
    _page = 1;
    notifyListeners();
  }
}
