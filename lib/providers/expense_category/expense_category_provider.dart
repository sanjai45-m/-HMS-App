import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/expense_category/expense_category_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class ExpenseCategoryProvider with ChangeNotifier {
  final _secureStorage = const FlutterSecureStorage();
  static const String _lastCategoryIdKey = 'last_expense_category_id';

  ExpenseCategory? _lastSelectedCategory;
  ExpenseCategory? get lastSelectedCategory => _lastSelectedCategory;
  bool _isLoading = false;
  String? _errorMessage;

  List<ExpenseCategory> _expenseCategories = [];
  Pagination? _pagination;

  int _currentPage = 1;
  int _limit = 10;
  String _searchQuery = '';
  bool? _statusFilter;


  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ExpenseCategory> get expenseCategories => _expenseCategories;
  Pagination? get pagination => _pagination;
  int get currentPage => _currentPage;
  int get limit => _limit;

  String? _orderBy;
  String? _order;

  String? get orderBy => _orderBy;
  String? get order => _order;

  Future<void> saveLastSelectedCategory(ExpenseCategory category) async {
    _lastSelectedCategory = category;
    await _secureStorage.write(
      key: _lastCategoryIdKey,
      value: category.expenseCategoryId.toString(),
    );
    notifyListeners();
  }

  Future<void> loadLastSelectedCategory() async {
    final lastIdString = await _secureStorage.read(key: _lastCategoryIdKey);
    if (lastIdString != null) {
      final lastId = int.tryParse(lastIdString);
      if (lastId != null && _expenseCategories.isNotEmpty) {
        try {
          _lastSelectedCategory = _expenseCategories.firstWhere(
                (category) => category.expenseCategoryId == lastId && category.status == true,
          );
        } catch (e) {
          _lastSelectedCategory = null;
        }
      }
    } else {
      _lastSelectedCategory = null;
    }
    notifyListeners();
  }

  void setSort(String? orderBy, String? order) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void clearSort() {
    _orderBy = null;
    _order = null;
    notifyListeners();
  }
  void setStatusFilter(bool? status) {
    _statusFilter = status;
    notifyListeners();
    fetchExpenseCategories(page: 1);
  }


  Future<bool> fetchExpenseCategories({
    int? page,
    int? limit,
    String? search,
    bool? status,
    bool getAll = false,
    BuildContext? context
  })
  async {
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

      if (page != null) _currentPage = page;
      if (limit != null) _limit = limit;
      if (search != null) _searchQuery = search;
      if (status != null) _statusFilter = status;

      notifyListeners();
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
      final url = Uri.parse("${BaseUrl.apiUrl}ExpenseCategory/GetAllExpenseCategoryByPagination");

      final request = ExpenseCategoryRequest(
        pagination: PaginationRequest(
          page: _currentPage,
          limit: getAll ? 10 : _limit,
        ),
        filter: FilterRequest(
          search: _searchQuery.isNotEmpty ? _searchQuery : null,
          status: _statusFilter,
          getAll: getAll,
          orderBy: _orderBy,
          branchId: finalBranchId,
          order: _order,
        ),
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final expenseCategoryResponse = ExpenseCategoryResponse.fromJson(body);
        if (expenseCategoryResponse.data != null) {
          final newItems = expenseCategoryResponse.data!.expenseCategory;

          if (_currentPage == 1) {
            _expenseCategories = newItems;
          } else {
            _expenseCategories.addAll(newItems);
          }

          _pagination = expenseCategoryResponse.data!.pagination;
          await loadLastSelectedCategory();
        }
        else {
          _expenseCategories = [];
          _pagination = null;
        }
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch expense categories.";
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> fetchAllExpenseCategories() async {
    return await fetchExpenseCategories(getAll: true);
  }

  Future<bool> loadNextPage() async {
    if (_pagination == null || _currentPage >= _pagination!.totalPages) {
      return false;
    }

    return await fetchExpenseCategories(
      page: _currentPage + 1,
      search: _searchQuery,
      status: _statusFilter,
    );

  }

  /// Searches expense categories
  Future<bool> searchExpenseCategories(String query) async {
    return await fetchExpenseCategories(search: query, page: 1);
  }

  /// Refreshes expense categories
  Future<bool> refreshExpenseCategories() async {
    return await fetchExpenseCategories(page: 1);
  }

  Future<bool> applySorting(String orderBy, String order) async {
    setSort(orderBy, order);
    return await fetchExpenseCategories(page: 1);
  }

  void clearData() {
    _expenseCategories = [];
    _pagination = null;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}