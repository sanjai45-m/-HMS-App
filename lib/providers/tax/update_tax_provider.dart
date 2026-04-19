import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/tax/update_tax_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateTaxProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<Map<String, dynamic>?> updateTax({
    required String taxId,
    required String taxName,
    required String description,
    required double percentage,
    required int branchId,
    bool status = true,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        notifyListeners();
        return null;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Tax/UpdateTax");

      final request = UpdateTaxRequest(
        taxId: int.parse(taxId),
        taxName: taxName,
        description: description,
        percentage: percentage,
        status: status,
        branchId: branchId,
      );

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          if (accessToken != null) 'Authorization': 'Bearer $accessToken',
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final updateResponse = UpdateTaxResponse.fromJson(body);
        _successMessage = updateResponse.message;
        _errorMessage = null;

        return {
          'success': true,
          'message': updateResponse.message,
          'data': body,
        };
      } else {
        _errorMessage = body['message'] ?? 'Failed to update tax.';
        _successMessage = null;
        return {
          'success': false,
          'message': _errorMessage,
        };
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      return {
        'success': false,
        'message': _errorMessage,
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
