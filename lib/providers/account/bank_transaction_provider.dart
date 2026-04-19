import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/account/bank_transaction_model.dart';
import '../login/refresh_token_provider.dart';

class BankTransactionProvider with ChangeNotifier {
  final List<BankTransactionModel> _transactions = [];
  Pagination? _pagination;

  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  final int _limit = 20;

  BankTransactionFilter _filter = BankTransactionFilter(
    status: true,
    getAll: false,
  );

  // Getters
  List<BankTransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalPagesCount => _pagination?.totalPages ?? 1;
  bool get hasMore => _pagination != null && _currentPage <= (_pagination!.totalPages ?? 1);
  double _openingBalance = 0.0;
  double _closingBalance = 0.0;

  double get openingBalance => _openingBalance;
  double get closingBalance => _closingBalance;

  void updateAccountId(int? accountId) {
    _filter = BankTransactionFilter(
      accountId: accountId,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updatePaymentType(String? paymentType) {
    _filter = BankTransactionFilter(
      accountId: _filter.accountId,
      status: _filter.status,
      paymentType: paymentType,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateDateRange(DateTime? from, DateTime? to) {
    _filter = BankTransactionFilter(
      accountId: _filter.accountId,
      status: _filter.status,
      paymentType: _filter.paymentType,
      fromDate: from?.toIso8601String(),
      toDate: to?.toIso8601String(),
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateDateFilter(String? fromDate, String? toDate) {
    _filter = BankTransactionFilter(
      accountId: _filter.accountId,
      status: _filter.status,
      fromDate: fromDate,
      toDate: toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateStatusFilter(bool? status) {
    _filter = BankTransactionFilter(
      accountId: _filter.accountId,
      status: status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: status == null,
    );
  }

  void updateSearchQuery(String query) {
    _filter = BankTransactionFilter(
      accountId: _filter.accountId,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: query.isEmpty ? null : query,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateSorting(String orderBy, String order) {
    _filter = BankTransactionFilter(
      accountId: _filter.accountId,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: orderBy.isEmpty ? null : orderBy,
      order: order.isEmpty ? null : order,
      getAll: false,
    );
  }

  void resetFilter() {
    _filter = BankTransactionFilter(getAll: true);
    notifyListeners();
  }

  Future<bool> fetchBankTransactions({bool loadMore = false}) async {
    if (_isLoading) return false;

    if (!loadMore) {
      _transactions.clear();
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

      final request = BankTransactionRequest(
        filter: _filter,
        pagination: PaginationRequest(page: _currentPage, limit: _limit),
      );

      final url = Uri.parse("${BaseUrl.apiUrl}Accounts/GetAllBankTransactions");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );
      final requestBody = json.encode(request.toJson());
      debugPrint("--- Request Body: $requestBody");
      final body = json.decode(response.body);
      if (response.statusCode == 200) {
        final result = BankTransactionResponse.fromJson(body);

        _pagination = result.pagination;
        _openingBalance = result.openingBalance;
        _closingBalance = result.closingBalance;

        if (result.data.isNotEmpty) {
          if (!loadMore) {
            _transactions.clear();
          }
          _transactions.addAll(result.data);
        }

        _currentPage++;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch bank transactions.";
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

  // Helper methods
  List<BankTransactionModel> getTransactionsByBank(String bankName) {
    if (bankName == "All Banks") return _transactions;
    return _transactions.where((t) => t.bankName == bankName).toList();
  }

  List<BankTransactionModel> getTransactionsByType(String paymentType) {
    if (paymentType == "All Types") return _transactions;
    return _transactions.where((t) => t.paymentType == paymentType).toList();
  }

  List<BankTransactionModel> getTransactionsBySource(String source) {
    if (source == "All Sources") return _transactions;
    return _transactions.where((t) => t.transactionSource == source).toList();
  }

  double getTotalCredit() {
    return _transactions
        .where((t) => t.paymentType == "Credit")
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getTotalDebit() {
    return _transactions
        .where((t) => t.paymentType == "Debit")
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getBalance() {
    return getTotalCredit() - getTotalDebit();
  }

  void clearData() {
    _transactions.clear();
    _pagination = null;
    _currentPage = 1;
    _errorMessage = null;
    _filter = BankTransactionFilter(getAll: true);
    notifyListeners();
  }

  void refresh() {
    clearData();
    fetchBankTransactions();
  }
}
