import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/purchase/purchase_list_response.dart';
import '../../models/purchase/purchase_request_model.dart';
import '../login/refresh_token_provider.dart';

// Add this helper function at the top of the file
String normalizeStatus(String status) {
  return status.toLowerCase().replaceAll(' ', '');
}

class PurchaseListProvider with ChangeNotifier {
  List<PurchaseItem> _paidPurchase = [];
  List<PurchaseItem> _unPaidPurchase = [];
  List<PurchaseItem> _partiallyPaidPurchase = [];

  bool _isPaidLoading = false;
  bool _isUnpaidLoading = false;
  bool _isPartialLoading = false;

  int _paidPage = 1;
  int _unpaidPage = 1;
  int _partialPage = 1;

  Pagination? _paidPagination;
  Pagination? _unpaidPagination;
  Pagination? _partialPagination;

  String? _errorMessage;

  // Sorting fields
  String _paidOrderBy = "";
  String _paidOrder = "";
  String _unpaidOrderBy = "";
  String _unpaidOrder = "";
  String _partialOrderBy = "";
  String _partialOrder = "";

  // Getters
  List<PurchaseItem> get paidPurchases => _paidPurchase;
  List<PurchaseItem> get unPaidPurchases => _unPaidPurchase;
  List<PurchaseItem> get partiallyPaidPurchases => _partiallyPaidPurchase;

  bool get isPaidLoading => _isPaidLoading;
  bool get isUnpaidLoading => _isUnpaidLoading;
  bool get isPartialLoading => _isPartialLoading;

  bool get hasMorePaid => _paidPagination == null || _paidPage <= _paidPagination!.totalPages;
  bool get hasMoreUnpaid => _unpaidPagination == null || _unpaidPage <= _unpaidPagination!.totalPages;
  bool get hasMorePartial => _partialPagination == null || _partialPage <= _partialPagination!.totalPages;

  String? get errorMessage => _errorMessage;

  void setPaidSorting({required String orderBy, required String order}) {
    _paidOrderBy = orderBy;
    _paidOrder = order;
    notifyListeners();
  }

  void setUnpaidSorting({required String orderBy, required String order}) {
    _unpaidOrderBy = orderBy;
    _unpaidOrder = order;
    notifyListeners();
  }

  void setPartialSorting({required String orderBy, required String order}) {
    _partialOrderBy = orderBy;
    _partialOrder = order;
    notifyListeners();
  }

  Future<bool> fetchPurchaseList({
    required String paymentStatus,
    bool loadMore = false,
    int? vendorId,
    String? fromDate,
    String? toDate,
    String? search,
  }) async {
    final normalizedStatus = normalizeStatus(paymentStatus);
    bool isPaid = normalizedStatus == "paid";
    bool isUnpaid = normalizedStatus == "notpaid";
    bool isPartial = normalizedStatus == "partiallypaid";

    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    if ((isPaid && _isPaidLoading) ||
        (isUnpaid && _isUnpaidLoading) ||
        (isPartial && _isPartialLoading)) {
      return false;
    }

    if (!loadMore) {
      if (isPaid) {
        _paidPurchase.clear();
        _paidPage = 1;
        _paidPagination = null;
      } else if (isUnpaid) {
        _unPaidPurchase.clear();
        _unpaidPage = 1;
        _unpaidPagination = null;
      } else {
        _partiallyPaidPurchase.clear();
        _partialPage = 1;
        _partialPagination = null;
      }
    }

    if (isPaid) {
      _isPaidLoading = true;
    } else if (isUnpaid) {
      _isUnpaidLoading = true;
    } else {
      _isPartialLoading = true;
    }

    _errorMessage = null;
    notifyListeners();

    try {
      final request = PurchaseListRequest(
        page: isPaid
            ? _paidPage
            : isUnpaid
            ? _unpaidPage
            : _partialPage,
        limit: 20,
        purchaseFilter: PurchaseFilter(
          vendorId: vendorId,
          fromDate: fromDate,
          toDate: toDate,
          search: search,
          orderBy: isPaid
              ? _paidOrderBy
              : isUnpaid
              ? _unpaidOrderBy
              : _partialOrderBy,
          order: isPaid
              ? _paidOrder
              : isUnpaid
              ? _unpaidOrder
              : _partialOrder,
        ),
      );

      final url = Uri.parse("${BaseUrl.apiUrl}Purchase/GetAllpurchase");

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
        if (responseBody['data'] == null) {
          _errorMessage = "Invalid response format: missing 'data' field";
          notifyListeners();
          return false;
        }

        final data = responseBody['data'];
        try {
          final result = PurchaseListResponse.fromJson(data);
          final normalizedStatus = normalizeStatus(paymentStatus);
          final filteredPurchases = result.purchases.where((p) {
            final current = normalizeStatus(p.paymentStatus ?? '');
            return current == normalizedStatus;
          }).toList();

          if (isPaid) {
            _paidPagination = result.pagination;
            _paidPurchase.addAll(filteredPurchases);
            _paidPage++;
          } else if (isUnpaid) {
            _unpaidPagination = result.pagination;
            _unPaidPurchase.addAll(filteredPurchases);
            _unpaidPage++;
          } else {
            _partialPagination = result.pagination;
            _partiallyPaidPurchase.addAll(filteredPurchases);
            _partialPage++;
          }

          notifyListeners();
          return true;
        } catch (parseError) {
          _errorMessage = "Failed to parse response: $parseError";
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch purchases. Status: ${response.statusCode}";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isPaidLoading = false;
      _isUnpaidLoading = false;
      _isPartialLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
