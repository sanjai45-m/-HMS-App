import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/account/account_list_model.dart';
import '../login/refresh_token_provider.dart';

class AccountsListProvider with ChangeNotifier {
  final List<AccountModel> _allLoadedAccounts = [];

  final List<AccountModel> _filteredAccounts = [];

  Pagination? _pagination;
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  final int _limit = 20;

  AccountFilter _filter = AccountFilter(getAll: true);

  final List<String> _availableStatuses = ["All Status", "Active", "Inactive"];

  String? _selectedAccountName;
  String? _selectedStatusLabel;
  String? _selectedSearchQuery;

  List<AccountModel> get accounts => _filteredAccounts;
  List<AccountModel> get allAccounts => _allLoadedAccounts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<String> get availableStatuses => _availableStatuses;

  List<String> get uniqueAccountNamesFromCurrentData {
    final names = _filteredAccounts
        .map((account) => account.bankName)
        .toSet()
        .toList();
    names.sort();
    return ["All Accounts", ...names];
  }

  List<String> get uniqueAccountNamesFromAllData {
    final names = _allLoadedAccounts
        .map((account) => account.bankName)
        .toSet()
        .toList();
    names.sort();
    return ["All Accounts", ...names];
  }


  void updateDate(String? date) {
    _filter = AccountFilter(
      status: _filter.status,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      date: date,
      getAll: false,
    );
  }


  int get currentPage => _currentPage;
  int get totalPagesCount => _pagination?.totalPages ?? 1;
  bool get hasMore =>
      _pagination != null && _allLoadedAccounts.length < _pagination!.total;

  void setGetAllFilter(bool getAll) {
    _filter = AccountFilter(
      status: _filter.status,
      searchTerm: _filter.searchTerm,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: getAll,
    );
    notifyListeners();
  }

  void updateSearchQuery(String? query) {
    _selectedSearchQuery = query;
    _filter = AccountFilter(
      status: _filter.status,
      searchTerm: query,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  // void updateDateRange({DateTime? from, DateTime? to}) {
  //   String? fromDateStr;
  //   String? toDateStr;
  //
  //   if (from != null) {
  //     fromDateStr = DateFormat('yyyy-MM-dd').format(from);
  //   }
  //
  //   if (to != null) {
  //     toDateStr = DateFormat('yyyy-MM-dd').format(to);
  //   }
  //
  //   _filter = AccountFilter(
  //     searchTerm: _filter.searchTerm,
  //     orderBy: _filter.orderBy,
  //     order: _filter.order,
  //     status: _filter.status,
  //     fromDate: fromDateStr,
  //     toDate: toDateStr,
  //     getAll: false,
  //   );
  // }

  void resetForGetAll() {
    _filter = AccountFilter(getAll: true);
    notifyListeners();
  }

  void updateStatusFilter(String statusLabel, {bool forceGetAll = false}) {
    bool? status;
    if (statusLabel == "Active") status = true;
    if (statusLabel == "Inactive") status = false;

    _filter = AccountFilter(
      status: status,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      getAll: forceGetAll,
    );

    _selectedStatusLabel = statusLabel;

    applyLocalFilters();
  }

  // void updateDateFilter(String? fromDate, {bool forceGetAll = false}) {
  //   _filter = AccountFilter(
  //     searchTerm: _filter.searchTerm,
  //     orderBy: _filter.orderBy,
  //     order: _filter.order,
  //     status: _filter.status,
  //     fromDate: fromDate,
  //     toDate: _filter.toDate,
  //     getAll: forceGetAll,
  //   );
  // }

  void updateSorting(String orderBy, String order) {
    _filter = AccountFilter(
      status: _filter.status,
      searchTerm: _filter.searchTerm,
      orderBy: orderBy.isEmpty ? null : orderBy,
      order: order.isEmpty ? null : order,
      getAll: false,
    );
  }

  void filterByAccountName(String? accountName) {
    _selectedAccountName = accountName;
    applyLocalFilters();
  }

  void filterByStatus(String? statusLabel) {
    _selectedStatusLabel = statusLabel;
    applyLocalFilters();
  }

  void applyLocalFilters() {
    List<AccountModel> result = List.from(_allLoadedAccounts);

    if (_selectedAccountName != null &&
        _selectedAccountName != "All Accounts") {
      result = result
          .where((account) => account.bankName == _selectedAccountName)
          .toList();
    }

    if (_selectedStatusLabel != null && _selectedStatusLabel != "All Status") {
      final bool statusBool = _selectedStatusLabel == "Active";
      result = result.where((account) => account.status == statusBool).toList();
    }

    if (_selectedSearchQuery != null && _selectedSearchQuery!.isNotEmpty) {
      final query = _selectedSearchQuery!.toLowerCase();
      result = result.where((account) {
        return account.bankName.toLowerCase().contains(query) ||
            account.bankAccountNo.toLowerCase().contains(query) ||
            account.bankNickName.toLowerCase().contains(query);
      }).toList();
    }

    // Update filtered accounts
    _filteredAccounts.clear();
    _filteredAccounts.addAll(result);
    notifyListeners();
  }

  void clearLocalFilters() {
    _selectedAccountName = null;
    _selectedStatusLabel = null;
    _selectedSearchQuery = null;

    _filteredAccounts.clear();
    _filteredAccounts.addAll(_allLoadedAccounts);
    notifyListeners();
  }

  Future<bool> fetchAccounts({bool loadMore = false}) async {
    if (_isLoading) return false;

    if (!loadMore) {
      _allLoadedAccounts.clear();
      _filteredAccounts.clear();
      _currentPage = 1;
      _pagination = null;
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

      final request = AccountRequest(
        filter: _filter,
        page: _currentPage,
        limit: _limit,
      );

      print('Fetching accounts with filter: ${request.toJson()}');

      final url = Uri.parse("${BaseUrl.apiUrl}Accounts/GetAllAccountsWithPagination",);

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
        final result = AccountsResponse.fromJson(body);

        _pagination = result.pagination;

        if (result.accounts.isNotEmpty) {
          _allLoadedAccounts.addAll(result.accounts);

          applyLocalFilters();

          _currentPage++;
        } else {
          _filteredAccounts.clear();
        }
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch accounts.";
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

  void clearData() {
    _allLoadedAccounts.clear();
    _filteredAccounts.clear();
    _pagination = null;
    _currentPage = 1;
    _errorMessage = null;
    _filter = AccountFilter(getAll: true);

    _selectedAccountName = null;
    _selectedStatusLabel = null;
    _selectedSearchQuery = null;

    notifyListeners();
  }

  bool get hasData => _allLoadedAccounts.isNotEmpty;
}
