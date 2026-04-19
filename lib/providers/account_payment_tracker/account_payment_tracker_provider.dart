import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/account/account_list_model.dart';
import '../../models/account_payment_tracker/account_payment_tracker_model.dart';
import '../login/refresh_token_provider.dart';

class AccountPaymentTrackerProvider with ChangeNotifier {
  final List<AccountPaymentTrackModel> _payments = [];
  List<AccountSummaryModel> _accountSummary = [];
  Pagination? _pagination;

  bool _isLoading = false;
  String? _errorMessage;
  int _currentPage = 1;
  final int _limit = 20;

  AccountPaymentTrackFilter _filter = AccountPaymentTrackFilter(
    status: true,
    getAll: false,
  );

  final List<String> _availablePaymentTypes = ["All Types", "Credit", "Debit"];

  final List<String> _availableStatuses = ["All Status", "Active", "Inactive"];

  List<AccountPaymentTrackModel> get payments => _payments;
  List<AccountSummaryModel> get accountSummary => _accountSummary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<String> get availablePaymentTypes => _availablePaymentTypes;
  List<String> get availableStatuses => _availableStatuses;
  int get currentPage => _currentPage;
  int get totalPagesCount => _pagination?.totalPages ?? 1;

  bool get hasMore =>
      _pagination != null && _payments.length < _pagination!.total;

  void updateAccountId(int? accountId) {
    _filter = AccountPaymentTrackFilter(
      accountId: accountId,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }
  void updateDateFilter(int? accountId,String? fromDate,  {bool forceGetAll = false}) {


    _filter = AccountPaymentTrackFilter(
      accountId: accountId,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updatePaymentTypeFilter(String typeLabel) {
    String? paymentType;
    if (typeLabel == "Credit" || typeLabel == "Debit") {
      paymentType = typeLabel;
    } else if (typeLabel == "All Types") {
      paymentType = null;
    }

    _filter = AccountPaymentTrackFilter(
      accountId: _filter.accountId,
      paymentType: paymentType,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateStatusFilter(String statusLabel) {
    bool? status;
    if (statusLabel == "Active") status = true;
    if (statusLabel == "Inactive") status = false;

    _filter = AccountPaymentTrackFilter(
      accountId: _filter.accountId,
      paymentType: _filter.paymentType,
      status: status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: status == null,
    );
  }

  void updateDateRange(DateTime? from, DateTime? to) {
    _filter = AccountPaymentTrackFilter(
      accountId: _filter.accountId,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: from?.toIso8601String().split('T').first,
      toDate: to?.toIso8601String().split('T').first,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: false,
    );
  }

  void updateSearchQuery(String query) {
    _filter = AccountPaymentTrackFilter(
      accountId: _filter.accountId,
      paymentType: _filter.paymentType,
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
    _filter = AccountPaymentTrackFilter(
      accountId: _filter.accountId,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: _filter.fromDate,
      toDate: _filter.toDate,
      searchTerm: _filter.searchTerm,
      orderBy: orderBy.isEmpty ? null : orderBy,
      order: order.isEmpty ? null : order,
      getAll: false,
    );
  }

  Future<bool> fetchAccountPayments({bool loadMore = false}) async {
    if (_isLoading) return false;

    if (!loadMore) {
      _payments.clear();
      _accountSummary.clear();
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

      final request = AccountPaymentTrackRequest(
        filter: _filter,
        pagination: PaginationRequest(page: _currentPage, limit: _limit),
      );

      final url = Uri.parse(
        "${BaseUrl.apiUrl}AccountPaymentTrack/GetAllAccountPaymentTrackerWithPagination",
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
        final result = AccountPaymentTrackResponse.fromJson(body);

        _pagination = result.pagination;

        if (result.payments.isNotEmpty) {
          for (var newPayment in result.payments) {
            if (!_payments.any(
              (existing) =>
                  existing.accountPaymentTrackId ==
                  newPayment.accountPaymentTrackId,
            )) {
              _payments.add(newPayment);
            }
          }
        }

        if (result.accountSummary.isNotEmpty) {
          _accountSummary = result.accountSummary;
        }

        _currentPage++;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch payment records.";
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
    _payments.clear();
    _accountSummary.clear();
    _pagination = null;
    _currentPage = 1;
    _errorMessage = null;
    _filter = AccountPaymentTrackFilter(getAll: true);
    notifyListeners();
  }
  void clearDateRange() {
    _filter = AccountPaymentTrackFilter(
      accountId: _filter.accountId,
      paymentType: _filter.paymentType,
      status: _filter.status,
      fromDate: null,
      toDate: null,
      searchTerm: _filter.searchTerm,
      orderBy: _filter.orderBy,
      order: _filter.order,
      getAll: true,
    );
  }

}
