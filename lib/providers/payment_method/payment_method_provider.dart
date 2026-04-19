import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/payment_method/payment_method_model.dart';
import '../login/refresh_token_provider.dart';

class PaymentMethodProvider with ChangeNotifier {
  List<PaymentMethodItem> _activePaymentMethods = [];
  List<PaymentMethodItem> _inactivePaymentMethods = [];
  List<PaymentMethodItem> _allPaymentMethods = [];

  bool _isActiveLoading = false;
  bool _isInactiveLoading = false;
  bool _isAllStatusLoading = false;
  String? _errorMessage;

  String? _searchTerm;

  List<PaymentMethodItem> get activePaymentMethods => _activePaymentMethods;
  List<PaymentMethodItem> get inactivePaymentMethods => _inactivePaymentMethods;
  List<PaymentMethodItem> get allPaymentMethods => _allPaymentMethods;

  bool get isActiveLoading => _isActiveLoading;
  bool get isInactiveLoading => _isInactiveLoading;
  bool get isAllStatusLoading => _isAllStatusLoading;
  String? get errorMessage => _errorMessage;
  String? get searchTerm => _searchTerm;

  void setSearchTerm(String? searchTerm) {
    _searchTerm = searchTerm;
    notifyListeners();
  }

  void clearFilters() {
    _searchTerm = null;
    notifyListeners();
  }

  void resetData() {
    _activePaymentMethods.clear();
    _inactivePaymentMethods.clear();
    _allPaymentMethods.clear();
    notifyListeners();
  }

  List<PaymentMethodItem> _filterBySearchTerm(
    List<PaymentMethodItem> items,
    String? searchTerm,
  ) {
    if (searchTerm == null || searchTerm.isEmpty) return items;

    return items.where((item) {
      return item.name.toLowerCase().contains(searchTerm.toLowerCase()) ||
          item.code.toLowerCase().contains(searchTerm.toLowerCase());
    }).toList();
  }

  Future<bool> fetchPaymentMethods({
    required String statusType,
    String? searchTerm,
  }) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();
    if (!isTokenValid) {
      _errorMessage = "Invalid or expired token.";
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    switch (statusType) {
      case "active":
        if (_isActiveLoading) return false;
        _isActiveLoading = true;
        break;
      case "inactive":
        if (_isInactiveLoading) return false;
        _isInactiveLoading = true;
        break;
      case "all":
        if (_isAllStatusLoading) return false;
        _isAllStatusLoading = true;
        break;
    }

    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse(
        "${BaseUrl.apiUrl}PaymentMethods/GetAllPaymentMethods",
      );

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        final result = PaymentMethodResponse.fromJson(responseBody);

        List<PaymentMethodItem> allData = result.data;

        final searchToUse = searchTerm ?? _searchTerm;
        if (searchToUse != null && searchToUse.isNotEmpty) {
          allData = _filterBySearchTerm(allData, searchToUse);
        }

        final activeItems = allData.where((item) => item.isActive).toList();
        final inactiveItems = allData.where((item) => !item.isActive).toList();

        switch (statusType) {
          case "active":
            _activePaymentMethods = activeItems;
            break;
          case "inactive":
            _inactivePaymentMethods = inactiveItems;
            break;
          case "all":
            _allPaymentMethods = allData;
            break;
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage =
            responseBody['message'] ?? "Failed to fetch payment methods.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      switch (statusType) {
        case "active":
          _isActiveLoading = false;
          break;
        case "inactive":
          _isInactiveLoading = false;
          break;
        case "all":
          _isAllStatusLoading = false;
          break;
      }
      notifyListeners();
    }
  }

  List<PaymentMethodItem> getDisplayPaymentMethods(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return _activePaymentMethods;
      case "Inactive":
        return _inactivePaymentMethods;
      default:
        return _allPaymentMethods;
    }
  }

  bool isLoadingForFilter(String currentStatusFilter) {
    switch (currentStatusFilter) {
      case "Active":
        return _isActiveLoading;
      case "Inactive":
        return _isInactiveLoading;
      default:
        return _isAllStatusLoading;
    }
  }

  void clearStatusFilter() {
    _activePaymentMethods.clear();
    _inactivePaymentMethods.clear();
    notifyListeners();
  }
}
