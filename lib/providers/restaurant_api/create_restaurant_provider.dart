// providers/food/create_food_item_provider.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/restaurant_model/create_restaurant_model.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class CreateRestaurantProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> CreateRestaurant(
    CreateRestaurantModel restaurant,
    List<File>? imageFiles,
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
      notifyListeners();

      print("=== CREATE RESTAURANT REQUEST DATA ===");
      print("Restaurant Name: ${restaurant.restaurantName}");
      print("Email: ${restaurant.email}");
      print("Phone: ${restaurant.mobileNumber}");
      print("BranchId: ${restaurant.branchId}");
      print("RestaurantTypeIds: ${restaurant.restaurantTypeIds}");
      print("CuisineIds: ${restaurant.cuisineIds}");
      print("OperatingDaysJson: ${restaurant.operatingDaysJson}");
      print("HasRoomService: ${restaurant.hasRoomService}");
      print("HasBuffet: ${restaurant.hasBuffet}");
      print("Images: ${restaurant.images}");
      print("======================================");

      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${BaseUrl.apiUrl}Restaurant/CreateRestaurant"),
      );

      request.headers['accept'] = '*/*';
      request.headers['Authorization'] = 'Bearer $accessToken';
      request.fields['BreakfastEnd'] = restaurant.breakfastEnd;
      request.fields['BuffetStart'] = restaurant.buffetStart;
      request.fields['OperatingDaysJson'] = restaurant.operatingDaysJson;
      request.fields['HasRoomService'] = restaurant.hasRoomService.toString();
      for (int i = 0; i < restaurant.restaurantTypeIds.length; i++) {
        request.fields['RestaurantTypeIds[$i]'] = restaurant
            .restaurantTypeIds[i]
            .toString();
      }
      request.fields['ClosingTime'] = restaurant.closingTime;
      request.fields['OpeningTime'] = restaurant.openingTime;
      request.fields['BreakfastStart'] = restaurant.breakfastStart;
      request.fields['RestaurantName'] = restaurant.restaurantName;
      request.fields['DinnerEnd'] = restaurant.dinnerEnd;
      request.fields['MobileNumber'] = restaurant.mobileNumber;
      request.fields['DinnerStart'] = restaurant.dinnerStart;
      request.fields['LunchEnd'] = restaurant.lunchEnd;
      request.fields['Status'] = restaurant.status.toString();
      for (int i = 0; i < restaurant.cuisineIds.length; i++) {
        request.fields['CuisineIds[$i]'] = restaurant.cuisineIds[i].toString();
      }
      request.fields['Images'] = restaurant.images.isNotEmpty
          ? restaurant.images.join(',')
          : '';
      request.fields['LunchStart'] = restaurant.lunchStart;
      request.fields['BuffetEnd'] = restaurant.buffetEnd;
      request.fields['HasBuffet'] = restaurant.hasBuffet.toString();
      request.fields['Email'] = restaurant.email;
      request.fields['Description'] = restaurant.description;
      request.fields['BranchId'] = restaurant.branchId.toString();
      print("=== MULTIPART FIELDS ===");
      request.fields.forEach((key, value) {
        print("$key: $value");
      });
      print("========================");
      print('Added of file is $imageFiles');
      // Add image files if provided
      if (imageFiles != null && imageFiles.isNotEmpty) {
        for (int i = 0; i < imageFiles.length; i++) {
          var file = imageFiles[i];
          var multipartFile = await http.MultipartFile.fromPath(
            'Images', // Field name for images
            file.path,
            filename: 'image_$i.jpg',
          );
          request.files.add(multipartFile);
          print("Added image: ${file.path}");
        }
      }

      // Send the request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("=== API RESPONSE ===");
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      print("===================");

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        // Use the correct response model
        final responseModel = CreateRestaurantModel.fromJson(body);
        _successMessage = 'Restaurant Created Successfully';
        notifyListeners();
        return true;
      } else {
        print('Error Response: ${response.body}');
        print('Status Code: ${response.statusCode}');

        // Try to get more detailed error message
        String errorMsg =
            "Failed to create Restaurant. Status: ${response.statusCode}";
        if (body is Map<String, dynamic>) {
          errorMsg = body['message'] ?? body['title'] ?? errorMsg;

          // Check for inner exception details
          if (body['innerException'] != null) {
            print("Inner Exception: ${body['innerException']}");
          }
        }

        _errorMessage = errorMsg;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print("Create Restaurant Exception: $e");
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
    notifyListeners();
  }
}
