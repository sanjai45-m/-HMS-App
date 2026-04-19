import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/laundry_service/laundry_service_model.dart';
import '../login/refresh_token_provider.dart';


class LaundryInvoicePaginationProvider with ChangeNotifier {
  List<LaundryInvoiceItemModel> _invoices = [];
  LaundryServicePagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  String? _errorMessage;

  String? _search;
  String? _status;
  int? _laundryVendorId;
  bool? _getAll;

  List<LaundryInvoiceItemModel> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  LaundryServicePagination? get pagination => _pagination;

  bool get hasMore =>
      _pagination != null && _page <= _pagination!.totalPages;

  void setFilters({
    String? search,
    String? status,
    int? laundryVendorId,
    bool? getAll,
  }) {
    _search = search;
    _status = status;
    _laundryVendorId = laundryVendorId;
    _getAll = getAll;
    notifyListeners();
  }

  void reset() {
    _invoices.clear();
    _pagination = null;
    _page = 1;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchLaundryInvoices({bool loadMore = false}) async {
    if (_isLoading) return;

    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();

    if (!isTokenValid) {
      _errorMessage = "Session expired. Please login again.";
      notifyListeners();
      return;
    }

    final accessToken =
    await tokenService.storage.read(key: 'access_token');

    final int pageToRequest = loadMore ? _page : 1;

    final request = LaundryInvoicePaginationRequest(
      page: pageToRequest,
      limit: 10,
      search: _search,
      status: _status,
      laundryVendorId: _laundryVendorId,
      getAll: _getAll,
    );

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryInvoice/GetAllLaundryInvoice",
      );
      print("📦 Request body (as JSON): ${json.encode(request.toJson())}");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null)
            "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final decoded = json.decode(response.body);
      for (var e in decoded["data"]) {
        print("ID: ${e["laundryInvoiceId"]}");
      }
      print("response: ${response.body}");

      if (response.statusCode == 200) {
        final parsed = LaundryInvoicePaginationResponse.fromJson(decoded);
        _pagination = parsed.pagination;
        if (loadMore) {
          _invoices.addAll(parsed.data);
          _page = pageToRequest + 1;
        } else {
          _invoices = parsed.data;
          _page = pageToRequest + 1;
        }
      } else {
        _errorMessage =
            decoded["message"] ?? "Failed to fetch laundry invoices.";
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
