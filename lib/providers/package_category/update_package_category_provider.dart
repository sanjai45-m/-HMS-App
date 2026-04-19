import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/package_category/update_package_category_model.dart';
import '../login/refresh_token_provider.dart';

class UpdatePackageCategoryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<Map<String, dynamic>?> updatePackageCategory({
    required int packageCategoryId,
    required String packageCategoryName,
    required String description,
    required int branchId,
    required bool status,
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

      final url = Uri.parse("${BaseUrl.apiUrl}PackageCategory/UpdatePackageCategory");

      final request = UpdatePackageCategoryRequest(
        packageCategoryId: packageCategoryId,
        packageCategoryName: packageCategoryName,
        description: description,
        branchId: branchId,
        status: status,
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
        final updateResponse = UpdatePackageCategoryResponse.fromJson(body);

        _successMessage = updateResponse.message;
        _errorMessage = null;

        return {
          'success': true,
          'message': updateResponse.message,
          'data': body
        };
      } else {
        _errorMessage = body['message'] ?? "Failed to update package category.";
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