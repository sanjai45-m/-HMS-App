import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/vendor/vendor_list_response_model.dart';
import '../../models/vendor/vendor_request_model.dart';
import '../login/refresh_token_provider.dart';

class VendorListProvider with ChangeNotifier {
  List<VendorItem> _vendors = [];
  List<VendorItem> _activeVendors = [];
  Pagination? _pagination;

  String? _orderBy;
  String? _order;
  String? _search;
  bool? _getAll;
  bool? _status;

  int _page = 1;
  final int _limit = 20;

  bool _isLoading = false;
  String? _errorMessage;

  List<VendorItem> get vendors => _vendors;
  List<VendorItem> get activeVendors => _activeVendors;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasMore =>
      _pagination != null && _page <= (_pagination?.totalPages ?? 0);

  void setSorting({required String orderBy, required String order}) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void setSearch(String search) {
    _search = search;
    notifyListeners();
  }

  void setFilter({bool? getAll, bool? status}) {
    _getAll = getAll;
    _status = status;
    notifyListeners();
  }

  Future<bool> fetchVendors({bool loadMore = false, bool? status}) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    if (_isLoading) return false;

    if (!loadMore) {
      _vendors.clear();
      _activeVendors.clear();
      _page = 1;
      _pagination = null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final request = VendorListRequest(
        paginationRequest: PaginationRequest(page: _page, limit: _limit),
        vendorFilter: VendorFilter(
          search: _search,
          orderBy: _orderBy,
          order: _order,
          getAll: _getAll,
          status: status ?? true,
        ),
      );

      final url = Uri.parse("${BaseUrl.apiUrl}Vendor/GetVendorList");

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
        final data = responseBody['data'];
        final result = VendorListResponse.fromJson(data);

        _pagination = result.pagination;
        if (result.vendors.isNotEmpty) {
          _vendors.addAll(result.vendors);
          _activeVendors.addAll(
            result.vendors.where((vendor) => vendor.status == true).toList(),
          );
          _page++;
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch vendors.";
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

  Future<bool> fetchActiveVendors({bool loadMore = false}) async {
    return await fetchVendors(loadMore: loadMore, status: true);
  }

  Future<bool> refreshActiveVendors() async {
    _vendors.clear();
    _activeVendors.clear();
    _page = 1;
    _pagination = null;
    return await fetchActiveVendors();
  }

  void filterActiveVendors() {
    _activeVendors = _vendors.where((vendor) => vendor.status == true).toList();
    notifyListeners();
  }

  int get activeVendorsCount => _activeVendors.length;
}
