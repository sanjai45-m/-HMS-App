// providers/food/create_food_item_provider.dart
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:hms_backoffice/models/addvendor/get_vendor.dart';
import 'package:hms_backoffice/models/addvendor/get_vendor_list_response.dart';
import 'package:hms_backoffice/models/food_beverage/Get_food_beverage_mode/get_food_item_model.dart';
import 'package:hms_backoffice/models/food_beverage/Get_food_beverage_mode/get_food_item_response_model.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/food_beverage/create_food_item_model.dart';
import '../login/refresh_token_provider.dart';

import 'package:hms_backoffice/models/food_beverage/Get_food_beverage_mode/get_food_item_response_model.dart'
    as api_models;

class GetVendorListProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  List<Vendors>? _vendors; // Use prefixed type

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<Vendors>? get vendors => _vendors; // Use prefixed type

  Future<bool> GetVendor(GetVendorListModel foodItem) async {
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
      _successMessage = null;
      _vendors = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Vendor/GetVendorList");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
        body: json.encode(foodItem.toJson()),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final responseModel = GetVendorListResponseModel.fromJson(
          body,
        ); // Use prefixed type
        _vendors = responseModel.data?.vendors;
        _successMessage = "Food items loaded successfully";
        print('Loaded ${_vendors?.length ?? 0} food items');
        notifyListeners();
        return true;
      } else {
        print('Error response: ${response.body}');
        _errorMessage = body['message'] ?? "Failed to load food items.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('Exception: $e');
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    _vendors = null;
    notifyListeners();
  }
}
