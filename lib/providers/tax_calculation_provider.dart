import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:http/http.dart' as http;
import 'dart:developer'as developer;
import '../models/tax_calculation/tax_calculation_request_model.dart';
import '../models/tax_calculation/tax_calculation_response_model.dart';
import 'login/refresh_token_provider.dart';

class TaxCalculationProvider extends ChangeNotifier {
  GstResponse? _gstResponse;
  bool _isLoading = false;
  String? _errorMessage;

  GstResponse? get gstResponse => _gstResponse;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  static const String _baseUrl = BaseUrl.apiUrl;
  static const String _calculateGstEndpoint = 'Booking/ProcessBookingCalculation';

  Future<bool> calculateGst(PricingModel pricingModel) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final url = Uri.parse('$_baseUrl$_calculateGstEndpoint');

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final headers = {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      };

      final body = pricingModel.toJson();
      print('The body is ${body}');

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        _gstResponse = GstResponse.fromJson(jsonResponse);
        developer.log('The calculation response is ${_gstResponse?.toJson()}');
        _errorMessage = null;
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }




}