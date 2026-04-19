import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../../models/laundry_service/laundry_service_product/list_laundry_service_product_model.dart';
import '../../login/refresh_token_provider.dart';

class LaundryProductPaginationProvider with ChangeNotifier {
  List<LaundryProductItem> _laundryProducts = [];
  LaundryProductPagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;

  bool? _status;
  int? _laundryProductId;
  String? _searchTerm;
  String? _orderBy;
  String? _order;
  bool? _getAll;

  List<LaundryProductItem> get laundryProducts => _laundryProducts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  LaundryProductPagination? get pagination => _pagination;
  String? get orderBy => _orderBy;
  String? get order => _order;

  bool get hasMore => _pagination != null && _page <= _pagination!.totalPages;

  void setFilters({
    bool? status,
    int? laundryProductId,
    String? searchTerm,
    String? orderBy,
    String? order,
    bool? getAll,
  }) {
    _status = status;
    _laundryProductId = laundryProductId;
    _searchTerm = searchTerm;
    _orderBy = orderBy;
    _order = order;
    _getAll = getAll;
    notifyListeners();
  }

  void reset() {
    _laundryProducts.clear();
    _pagination = null;
    _page = 1;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchLaundryServiceProducts({bool loadMore = false}) async {
    if (_isLoading) return;

    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();

    if (!isTokenValid) {
      _errorMessage = "Session expired. Please login again.";
      notifyListeners();
      return;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    final int pageToRequest = loadMore ? _page : 1;

    final request = LaundryProductPaginationRequest(
      page: pageToRequest,
      limit: 25,
      status: _status,
      laundryProductId: _laundryProductId,
      searchTerm: _searchTerm,
      orderBy: _orderBy,
      order: _order,
      getAll: _getAll,
    );

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryProduct/GetAllLaundryProductsWithPagination",
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final decoded = json.decode(response.body);

      if (response.statusCode == 200) {
        final parsed = LaundryProductPaginationResponse.fromJson(decoded);

        _pagination = parsed.pagination;

        if (loadMore) {
          _laundryProducts.addAll(parsed.laundryProducts);
          _page = pageToRequest + 1;
        } else {
          _laundryProducts = parsed.laundryProducts;
          _page = pageToRequest + 1;
        }
      } else {
        _errorMessage =
            decoded["message"] ?? "Failed to fetch laundry products.";
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
