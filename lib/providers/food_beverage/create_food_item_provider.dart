// providers/food/create_food_item_provider.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/food_beverage/update_food_item_model.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/food_beverage/create_food_item_model.dart';
import '../login/refresh_token_provider.dart';

class CreateFoodItemProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  int? _createdFoodItemId;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  int? get createdFoodItemId => _createdFoodItemId;

  Future<bool> createFoodItem(CreateFoodItemModel foodItem) async {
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
      _createdFoodItemId = null;
      notifyListeners();

      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${BaseUrl.apiUrl}FoodAndBeverage/CreateFoodItem"),
      );

      // Add headers
      request.headers['Authorization'] = 'Bearer $accessToken';

      // Add text fields - convert arrays to JSON strings
      request.fields['RestaurantId'] = foodItem.restaurantId.toString();
      request.fields['FoodCategoryId'] = foodItem.foodCategoryId.toString();
      request.fields['FoodName'] = foodItem.foodName;
      request.fields['Kcal'] = foodItem.kcal.toString();
      request.fields['Price'] = foodItem.price.toString();
      request.fields['Description'] = foodItem.description;
      request.fields['IsVeg'] = foodItem.isVeg.toString();
      request.fields['IsActive'] = foodItem.isActive.toString();

      // Convert arrays to JSON strings
      request.fields['FoodTypeIds'] = json.encode(foodItem.foodTypeIds);
      request.fields['RestaurantTaxJson'] = foodItem.restaurantTaxJson;
      request.fields['RoomServiceTaxes'] = foodItem.roomServiceTaxes;

      // Add image files

      if (foodItem.Image != null) {
        final file = File(foodItem.Image!.path);
        if (await file.exists()) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'Image',
              foodItem.Image!.path,
              filename: 'food_image.jpg',
              contentType: MediaType('image', 'jpeg'),
            ),
          );
          print('Adding new image file: ${foodItem.Image!.path}');
        }
      }



      // Print request for debugging
      print('Sending FoodTypeIds: ${json.encode(foodItem.foodTypeIds)}');
      print('Sending RestaurantTaxJson: ${foodItem.restaurantTaxJson}');

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final responseModel = CreateFoodItemResponseModel.fromJson(body);
        _successMessage = responseModel.message;
        _createdFoodItemId = responseModel.foodItemId;
        notifyListeners();
        return true;
      } else {
        print('Error Response: ${response.body}');
        print('Status Code: ${response.statusCode}');
        _errorMessage =
            body['message'] ??
            body['title'] ??
            "Failed to create food item. Status: ${response.statusCode}";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateFooditem(
    UpdateFoodItemModel foodItem,
    int foodbeverageid,
    BuildContext context,
  ) async {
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
      _createdFoodItemId = null;
      notifyListeners();

      // Multipart request
      final url = Uri.parse(
        "${BaseUrl.apiUrl}FoodAndBeverage/UpdateFoodItem?foodItemId=$foodbeverageid",
      );

      var request = http.MultipartRequest("POST", url);

      // Authorization header only (Content-Type must NOT be set manually)
      request.headers['Authorization'] = 'Bearer $accessToken';

      // Add required fields
      request.fields['FoodCategoryId'] = foodItem.foodCategoryId.toString();
      request.fields['FoodName'] = foodItem.foodName;
      request.fields['Kcal'] = foodItem.kcal.toString();
      request.fields['Price'] = foodItem.price.toString();
      request.fields['Description'] = foodItem.description;
      request.fields['IsVeg'] = foodItem.isVeg.toString();
      request.fields['IsActive'] = foodItem.isActive.toString();
      request.fields['FoodTypeIds'] = json.encode(foodItem.foodTypeIds);
      request.fields['RestaurantTaxJson'] = foodItem.restaurantTaxJson;
      request.fields['RoomServiceTaxes'] = foodItem.roomServiceTaxes;
      request.fields['DeleteImage'] = foodItem.DeleteImage.toString();

 if (foodItem.Image != null) {
    final file = File(foodItem.Image!.path);
    if (await file.exists()) {
    // Try different field names
    request.files.add(
    await http.MultipartFile.fromPath(
    'Image',
    foodItem.Image!.path,
    filename: 'food_image.jpg',
    contentType: MediaType('image', 'jpeg'),
    ),
    );
    print('Adding new image file: ${foodItem.Image!.path}');
    }
    }
      final streamedResponse = await request.send();
      print('payload is $streamedResponse');

      final response = await http.Response.fromStream(streamedResponse);
      final responseBody = response.body;

      print("=== UPDATE RESPONSE ===");
      print("STATUS: ${response.statusCode}");
      print("BODY: $responseBody");

      dynamic body;
      try {
        body = json.decode(responseBody);
      } catch (_) {
        body = {"message": "Invalid server response"};
      }
      request.fields.forEach((key, value) => print("  $key: $value"));

      // Success
      if (response.statusCode == 200) {
        _successMessage = body["message"] ?? "Food item updated successfully";
        _createdFoodItemId =
            body["foodItemId"] ?? body["data"]?["foodItemId"] ?? foodbeverageid;

        notifyListeners();
        return true;
      }

      // Bad Request (400)
      if (response.statusCode == 400) {
        _errorMessage = body["message"] ?? "Bad request";
        notifyListeners();
        return false;
      }

      // Other errors
      _errorMessage =
          body["message"] ??
          body["title"] ??
          "Failed with status ${response.statusCode}";
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print("EXCEPTION in updateFooditem() → $e");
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
    _createdFoodItemId = null;
    notifyListeners();
  }
}
