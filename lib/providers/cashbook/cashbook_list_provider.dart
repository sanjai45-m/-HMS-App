import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/cashbook/cashbook_list_model.dart';
import '../login/refresh_token_provider.dart';

class CashbookProvider with ChangeNotifier {
  final List<CashbookTransactionModel> _transactions = [];
  Pagination? _pagination;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  final int _limit = 20;
  double _openingBalance = 0.0;
  double _closingBalance = 0.0;

  double get openingBalance => _openingBalance;

  double get closingBalance => _closingBalance;

  CashbookFilter _filter = CashbookFilter(getAll: true);

  List<CashbookTransactionModel> get transactions => _transactions;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  bool get hasMore =>
      _pagination != null && _transactions.length < _pagination!.total;

  void updateDate(DateTime? fromDate, DateTime? toDate) {
    _fromDate = fromDate;
    _toDate = toDate;
    _filter = CashbookFilter(
      fromDate: fromDate?.toIso8601String(),
      toDate: toDate?.toIso8601String(),
      paymentType: _filter.paymentType,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: fromDate == null && toDate == null,
    );
  }

  void updatePaymentType(String? type) {
    _filter = CashbookFilter(
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      paymentType: type,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateSearch(String? query) {
    _filter = CashbookFilter(
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      paymentType: _filter.paymentType,
      searchTerm: query,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateSorting(String? orderBy, String? order) {
    _filter = CashbookFilter(
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      paymentType: _filter.paymentType,
      searchTerm: _filter.searchTerm,
      orderBy: orderBy,
      order: order,
      getAll: false,
    );
  }

  Future<bool> fetchCashbook({bool loadMore = false}) async {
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

      final request = CashbookRequest(
        filter: _filter,
        pagination: PaginationRequest(page: _currentPage, limit: _limit),
      );
      print("The payload is ${request.toJson()}");
      final url = Uri.parse(
        "${BaseUrl.apiUrl}CashBookTransaction/GetAllCashBookTransactions",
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
        final result = CashbookResponse.fromJson(body);
        _pagination = result.pagination;
        _openingBalance = result.openingBalance;
        _closingBalance = result.closingBalance;

        _transactions.addAll(result.date);
        _currentPage++;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch cashbook.";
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

  void clear() {
    _transactions.clear();
    _pagination = null;
    _currentPage = 1;
    _openingBalance = 0.0;
    _closingBalance = 0.0;
    _filter = CashbookFilter(getAll: true);
    notifyListeners();
  }
}
