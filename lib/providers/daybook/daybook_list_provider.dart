import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/daybook/daybook_list_model.dart';
import '../login/refresh_token_provider.dart';


class DayCashBookProvider with ChangeNotifier {
  final List<CashBookModel> _cashBook = [];
  final List<DayBookModel> _dayBook = [];
  final List<BankSummaryModel> _bankSummary = [];

  Pagination? _pagination;

  DateTime? _fromDate;
  DateTime? _toDate;

  bool _isLoading = false;
  String? _errorMessage;

  int _currentPage = 1;
  final int _limit = 10;

  double _openingBalance = 0.0;
  double _closingBalance = 0.0;

  double get openingBalance => _openingBalance;
  double get closingBalance => _closingBalance;

  List<CashBookModel> get cashBook => _cashBook;
  List<DayBookModel> get dayBook => _dayBook;
  List<BankSummaryModel> get bankSummary => _bankSummary;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasMore =>
      _pagination != null &&
          (_cashBook.length + _dayBook.length) < _pagination!.total;

  DayCashBookFilter _filter = DayCashBookFilter(getAll: true);

  void updateDate(DateTime? fromDate, DateTime? toDate) {
    _fromDate = fromDate;
    _toDate = toDate;
    _filter = DayCashBookFilter(
      fromDate: fromDate?.toIso8601String(),
      toDate: toDate?.toIso8601String(),
      source: _filter.source,
      transactionType: _filter.transactionType,
      getAll: fromDate == null && toDate == null,
    );
  }

  void updateSource(String? source , int? accountId) {
    _filter = DayCashBookFilter(
      source: source,
      accountId: accountId,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      transactionType: _filter.transactionType,
      getAll: false,
    );
  }

  void updateTransactionType(String? type , int? accountId) {
    _filter = DayCashBookFilter(
      source: _filter.source,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      accountId: accountId,
      transactionType: type,
      getAll: false,
    );
  }

  Future<bool> fetchDayCashBook({bool loadMore = false}) async {
    if (_isLoading) return false;

    if (!loadMore) {
      _cashBook.clear();
      _dayBook.clear();
      _bankSummary.clear();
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

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final request = DayCashBookRequest(
        filter: _filter,
        pagination: PaginationRequest(page: _currentPage, limit: _limit),
      );

      final url = Uri.parse(
        "${BaseUrl.apiUrl}DayCashBook/GetDayCashBookWithPagination",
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
        final result = DayCashBookResponse.fromJson(body);

        _pagination = result.data.pagination;
        _openingBalance = result.data.cashOpeningBalance;
        _closingBalance = result.data.cashClosingBalance;

        _cashBook.addAll(result.data.cashBook);
        _dayBook.addAll(result.data.dayBook);
        _bankSummary.addAll(result.data.bankSummary);

        _currentPage++;
        return true;
      } else {
        _errorMessage = body['message'] ?? 'Failed to fetch day cash book.';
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
    _cashBook.clear();
    _dayBook.clear();
    _bankSummary.clear();
    _pagination = null;
    _currentPage = 1;
    _openingBalance = 0.0;
    _closingBalance = 0.0;
    _filter = DayCashBookFilter(getAll: true);
    notifyListeners();
  }
}
