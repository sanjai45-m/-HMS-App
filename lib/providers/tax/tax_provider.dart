import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/tax/get_all_tax_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllTaxProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  GetAllTaxModel? _taxes;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  GetAllTaxModel? get taxes => _taxes;

  List<Tax> get activeTaxes =>
      _taxes?.tax.where((tax) => tax.status).toList() ?? [];
  List<Tax> get inactiveTaxes =>
      _taxes?.tax.where((tax) => !tax.status).toList() ?? [];

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess(String? msg) {
    _successMessage = msg;
    notifyListeners();
  }

  Future<bool> fetchAllTaxes() async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        _setLoading(false);
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final uri = Uri.parse("${BaseUrl.apiUrl}Tax/GetAllTax");

      final response = await http.get(
        uri,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body is Map<String, dynamic>) {
          _taxes = GetAllTaxModel.fromJson(body);
        } else {
          _taxes = GetAllTaxModel(tax: []);
        }
        _setSuccess('Taxes fetched successfully.');
        return true;
      } else {
        _setError(
          body is Map
              ? (body['message'] ?? ErrorUtils.extractErrorMessage(body))
              : ErrorUtils.extractErrorMessage(response),
        );
        return false;
      }
    } catch (e) {
      _setError(ErrorUtils.extractErrorMessage(e));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get tax by ID
  Tax? getTaxById(int taxId) {
    return _taxes?.tax.firstWhere(
      (tax) => tax.taxId == taxId,
      orElse: () => throw Exception('Tax not found'),
    );
  }

  /// Get taxes by branch ID
  List<Tax> getTaxesByBranchId(int branchId) {
    return _taxes?.tax.where((tax) => tax.branchId == branchId).toList() ?? [];
  }

  /// Get taxes by status
  List<Tax> getTaxesByStatus(bool status) {
    return _taxes?.tax.where((tax) => tax.status == status).toList() ?? [];
  }

  /// Get mapped items for a specific tax and category
  List<String> getMappedItemsForCategory(int taxId, String categoryTitle) {
    final tax = getTaxById(taxId);
    if (tax != null) {
      final mappedTax = tax.mappedTaxes.firstWhere(
        (mt) => mt.title == categoryTitle,
        orElse: () => MappedTax(title: categoryTitle, names: []),
      );
      return mappedTax.names;
    }
    return [];
  }

  /// Clear cached taxes & messages
  void clear() {
    _taxes = null;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Reset only messages (keeps cached taxes)
  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
