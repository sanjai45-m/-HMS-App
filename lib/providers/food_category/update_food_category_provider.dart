// providers/food_category/update_food_category_provider.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class UpdateFoodCategoryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updateFoodCategory({
    required int foodCategoryId,
    required String foodCategoryName,
    required int restaurantId,
    required String description,
    required bool status,
    File? image,
  }) async {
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
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}FoodCategory/UpdateFoodCategory?foodCategoryId=$foodCategoryId");

      // Create multipart request
      final request = http.MultipartRequest('POST', url);

      // Add headers
      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }


      request.fields['FoodCategoryName'] = foodCategoryName;
      request.fields['RestaurantId'] = restaurantId.toString();
      request.fields['Description'] = description;
      request.fields['Status'] = status.toString();

      // Add image if provided
      if (image != null) {
        final String? mimeType = lookupMimeType(image.path) ?? 'image/jpeg';
        final mediaType = MediaType.parse(mimeType!);

        final multipartFile = await http.MultipartFile.fromPath(
          'image',
          image.path,
          contentType: mediaType,
        );
        request.files.add(multipartFile);
      }

      // Log the request for debugging
      debugPrint("Request URL: ${request.method} ${request.url}");
      debugPrint("Request Headers: ${request.headers}");
      debugPrint("Request Fields: ${request.fields}");
      debugPrint("Restaurant ID: $restaurantId");

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // Log the response for debugging
      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.body}");

      final body = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "Food category updated successfully.";
        return true;
      } else {
        _errorMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "Failed to update food category. Status: ${response.statusCode}";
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

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}