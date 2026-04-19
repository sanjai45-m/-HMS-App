import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/item/item_request_model.dart';
import '../../models/item/item_response_model.dart';
import '../../models/item/stock_adjustment_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class ItemListProvider with ChangeNotifier {
  List<Item> _items = [];
  String? _orderBy;
  String? _order;
  bool? _getAll;

  Pagination? _pagination;
  int _currentPage = 1;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _successMessage;

  List<Item> get items => _items;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;

  // FIX 1: Change '<' to '<=' so it can load the final page
  bool get hasMore =>
      _pagination != null && _currentPage <= (_pagination?.totalPages ?? 0);

  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String? get orderBy => _orderBy;
  String? get order => _order;
  List<Item> get activeItems {
    return _items.where((type) => type.status == true).toList();
  }

  void setSort(String orderBy, String order) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void clearSort() {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void setGetAll(bool value) {
    _getAll = value;
  }

  Future<bool> fetchItems({
    bool loadMore = false,
    String? searchTerm,
    bool? status,
    BuildContext? context,
  }) async {
    // Prevent multiple calls
    if (_isLoading || _isLoadingMore) {
      return false;
    }

    if (!loadMore) {
      _isLoading = true;
      _items.clear();
      _currentPage = 1;
      _pagination = null;
    } else {
      _isLoadingMore = true;
    }

    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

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

      final request = ItemRequestModel(
        filter: ItemFilter(
          getAll: _getAll,
          branchId: finalBranchId,
          status: status,
          search: searchTerm,
          orderBy: _orderBy,
          order: _order,
        ),
        pagination: PaginationRequest(
          // FIX 2: Use _currentPage directly.
          // Since you increment _currentPage AFTER a success,
          // it already points to the NEXT page.
          page: loadMore ? _currentPage : 1,
          limit: 10,
        ),
      );

      final uri = Uri.parse("${BaseUrl.apiUrl}Item/GetAllItemList");
      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200) {
        if (body is Map<String, dynamic>) {
          final itemListModel = ItemListModel.fromJson(body);
          _pagination = itemListModel.data.pagination;

          if (itemListModel.data.items.isNotEmpty) {
            if (loadMore) {
              _items.addAll(itemListModel.data.items);
              _currentPage++; // Prepare for next page
            } else {
              _items = itemListModel.data.items;
              _currentPage =
                  2;
            }
          }

          _successMessage = itemListModel.message;
        } else {
          if (!loadMore) {
            _items = [];
          }
          _successMessage = 'No items found.';
        }
        return true;
      } else {
        final errorMsg = body is Map
            ? (body['message'] ?? ErrorUtils.extractErrorMessage(body))
            : ErrorUtils.extractErrorMessage(response);
        _setError(errorMsg);
        return false;
      }
    } catch (e) {
      final errorMsg = ErrorUtils.extractErrorMessage(e);
      _setError(errorMsg);
      return false;
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // ... (Rest of your methods adjustStock, loadMoreItems, etc. remain the same)

  Future<bool> adjustStock(StockAdjustmentRequest request) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final uri = Uri.parse("${BaseUrl.apiUrl}Item/AdjustStock");
      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200 || response.statusCode == 201) {
        String successMessage = 'Stock adjusted successfully';

        if (body is Map<String, dynamic>) {
          final adjustmentResponse = StockAdjustmentResponse.fromJson(body);
          successMessage = adjustmentResponse.message;
          await fetchItems();

          _setSuccess(successMessage);
          return true;
        } else {
          await fetchItems();
          _setSuccess(successMessage);
          return true;
        }
      } else {
        final errorMsg = body is Map
            ? (body['message'] ?? ErrorUtils.extractErrorMessage(body))
            : ErrorUtils.extractErrorMessage(response);
        _setError(errorMsg);
        return false;
      }
    } catch (e) {
      final errorMsg = ErrorUtils.extractErrorMessage(e);
      _setError(errorMsg);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreItems({String? searchTerm, bool? status}) async {
    // Basic check before making call
    if (!hasMore || _isLoadingMore || _isLoading) return;
    await fetchItems(loadMore: true, searchTerm: searchTerm, status: status);
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess(String? msg) {
    _successMessage = msg;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _errorMessage = null;
    _successMessage = null;
    _currentPage = 1;
    _pagination = null;
    _orderBy = null;
    _order = null;
    notifyListeners();
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
