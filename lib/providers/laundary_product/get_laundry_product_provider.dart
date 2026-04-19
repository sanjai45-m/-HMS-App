import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundary_product/laundary_product_model.dart';
import '../login/refresh_token_provider.dart';

class GetLaundryProductProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<LaundryProduct> _laundryProducts = [];
  PaginationInfo? _pagination;

  int _currentPage = 1;
  int _limit = 10;
  String _searchTerm = '';
  bool? _statusFilter;
  String? _fromDate;
  String? _toDate;

  String? _orderBy;
  String? _order;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<LaundryProduct> get laundryProducts => _laundryProducts;
  PaginationInfo? get pagination => _pagination;
  int get currentPage => _currentPage;
  int get limit => _limit;
  String? get orderBy => _orderBy;
  String? get order => _order;

  Future<bool> fetchLaundryProducts({
    int? page,
    int? limit,
    String? searchTerm,
    bool? status,
    String? fromDate,
    String? toDate,
    String? orderBy,
    String? order,
    bool getAll = false,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentPage = page ?? _currentPage;
      _limit = limit ?? _limit;
      _searchTerm = searchTerm ?? _searchTerm;
      _statusFilter = status ?? _statusFilter;
      _fromDate = fromDate ?? _fromDate;
      _toDate = toDate ?? _toDate;

      if (orderBy != null) {
        _orderBy = orderBy;
      }
      if (order != null) {
        _order = order;
      }
      if (orderBy == null && order == null) {
        _orderBy = null;
        _order = null;
      }

      final effectiveOrderBy = _orderBy ?? "createdDate";
      final effectiveOrder = _order ?? "desc";

      debugPrint(
          "SORT → orderBy=$effectiveOrderBy | order=$effectiveOrder | page=$_currentPage");

      final request = LaundryProductRequest(
        pagination: PaginationRequest(
          page: _currentPage,
          limit: getAll ? 10 : _limit,
        ),
        filter: FilterRequest(
          status: _statusFilter,
          searchTerm:
          _searchTerm != null && _searchTerm!.isNotEmpty ? _searchTerm : null,
          fromDate: _fromDate ?? null,
          toDate: _toDate ?? null,
          orderBy: effectiveOrderBy ,
          order: effectiveOrder ,
          getAll: getAll,
        ),
      );
      print("REQUEST JSON: ${jsonEncode(request.toJson())}");
      final response = await http.post(
        Uri.parse("${BaseUrl.apiUrl}Laundry/GetPagedLaundryServices"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer YOUR_TOKEN",
        },
        body: jsonEncode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final model = GetLaundryProductResponse.fromJson(body);

        _laundryProducts = model.data;
        _pagination = model.pagination;
        return true;
      } else {
        _errorMessage = "Failed to load data";
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<bool> fetchAllLaundryProducts() async {
    return await fetchLaundryProducts(getAll: true);
  }

  /// Load next page for pagination
  Future<bool> loadNextPage() async {
    if (_pagination == null || _currentPage >= _pagination!.totalPages) {
      return false;
    }

    return await fetchLaundryProducts(page: _currentPage + 1);
  }

  /// Search laundry products
  Future<bool> searchProducts(String searchTerm) async {
    return await fetchLaundryProducts(searchTerm: searchTerm, page: 1);
  }

  /// Filter by status
  Future<bool> filterByStatus(bool? status) async {
    return await fetchLaundryProducts(status: status, page: 1);
  }

  /// Set date range filter
  Future<bool> setDateRange({String? fromDate, String? toDate}) async {
    return await fetchLaundryProducts(fromDate: fromDate, toDate: toDate, page: 1);
  }

  /// Set sorting parameters
  void setSort(String orderBy, String order) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  /// Apply sorting and refresh data
  Future<bool> applySorting(String orderBy, String order) async {
    setSort(orderBy, order);
    return await fetchLaundryProducts(page: 1);
  }

  /// Clears sorting
  void clearSort() {
    _orderBy = null;
    _order = null;
    notifyListeners();
  }

  /// Clear all filters and refresh
  Future<bool> clearFilters() async {
    _searchTerm = '';
    _statusFilter = null;
    _fromDate = null;
    _toDate = null;
    clearSort();
    return await fetchLaundryProducts(page: 1);
  }

  /// Refresh data (reload first page)
  Future<bool> refreshData() async {
    return await fetchLaundryProducts(page: 1);
  }

  /// Clear all data
  void clearData() {
    _laundryProducts = [];
    _pagination = null;
    _errorMessage = null;
    _currentPage = 1;
    _isLoading = false;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Set page limit
  Future<bool> setLimit(int newLimit) async {
    if (newLimit <= 0) return false;
    _limit = newLimit;
    return await fetchLaundryProducts(page: 1);
  }

  // Helper methods to access laundry product properties easily
  List<LaundryProduct> get activeProducts {
    return _laundryProducts.where((product) => product.status).toList();
  }

  List<LaundryProduct> get inactiveProducts {
    return _laundryProducts.where((product) => !product.status).toList();
  }

  LaundryProduct? getProductById(int id) {
    try {
      return _laundryProducts.firstWhere((product) => product.laundryProductId == id);
    } catch (e) {
      return null;
    }
  }

  // Get service names for a specific product
  List<String> getServiceNames(int productId) {
    final product = getProductById(productId);
    return product?.serviceNames ?? [];
  }

  // Get formatted date for a specific product
  String? getFormattedCreatedDate(int productId) {
    final product = getProductById(productId);
    return product?.formattedCreatedDate;
  }
}