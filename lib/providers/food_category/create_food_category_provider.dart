import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/food_category/create_food_category_model.dart';
import '../login/refresh_token_provider.dart';

class CreateFoodCategoryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createFoodCategory({
    required String foodCategoryName,
    required int restaurantId,
    required String description,
    XFile? image,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}FoodCategory/CreateFoodCategory");

      // Create multipart request
      var request = http.MultipartRequest('POST', url);

      // Add headers
      request.headers['Authorization'] = 'Bearer $accessToken';
      request.headers['Content-Type'] = 'multipart/form-data';

      // Add image file only if it exists
      if (image != null) {
        var imageFile = await http.MultipartFile.fromPath(
          'Image', // Make sure this matches your API expectation
          image.path,
        );
        request.files.add(imageFile);
      }

      // Add other fields as form data - ensure field names match your API
      request.fields['FoodCategoryName'] = foodCategoryName;
      request.fields['RestaurantId'] = restaurantId.toString();
      request.fields['Description'] = description;

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      final body = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final createResponse = CreateFoodCategoryResponse.fromJson(body);
        _successMessage = createResponse.message;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = body['message'] ?? body['Message'] ?? "Failed to create food category. Status: ${response.statusCode}";
        _successMessage = null;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      notifyListeners();
      return false;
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

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}