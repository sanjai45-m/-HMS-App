// // providers/food/create_food_item_provider.dart
// import 'dart:convert';
// import 'package:flutter/cupertino.dart';
// import 'package:http/http.dart' as http;
// import '../../core/utils/constant.dart';
// import '../../core/utils/error_utils.dart';
// import '../../models/food_beverage/create_food_item_model.dart';
// import '../login/refresh_token_provider.dart';
//
// class CreateFoodItemProvider with ChangeNotifier {
//   bool _isLoading = false;
//   String? _errorMessage;
//   String? _successMessage;
//   int? _createdFoodItemId;
//
//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   String? get successMessage => _successMessage;
//   int? get createdFoodItemId => _createdFoodItemId;
//
//   Future<bool> createFoodItem(CreateFoodItemModel foodItem) async {
//     try {
//       final tokenService = TokenService();
//       final isTokenValid = await tokenService.ensureValidAccessToken();
//
//       if (!isTokenValid) {
//         _errorMessage = 'Session expired. Please log in again.';
//         notifyListeners();
//         return false;
//       }
//
//       final accessToken = await tokenService.storage.read(key: 'access_token');
//
//       _isLoading = true;
//       _errorMessage = null;
//       _successMessage = null;
//       _createdFoodItemId = null;
//       notifyListeners();
//
//       final url = Uri.parse("${BaseUrl.apiUrl}FoodAndBeverage/CreateFoodItem");
//
//       final response = await http.post(
//         url,
//         headers: {
//           "Content-Type": "application/json",
//           if (accessToken != null) "Authorization": "Bearer $accessToken",
//         },
//         body: json.encode(foodItem.toJson()),
//       );
//
//       final body = json.decode(response.body);
//
//       if (response.statusCode == 200) {
//         final responseModel = CreateFoodItemResponseModel.fromJson(body);
//         _successMessage = responseModel.message;
//         _createdFoodItemId = responseModel.foodItemId;
//         notifyListeners();
//         return true;
//       } else {
//         _errorMessage = body['message'] ?? "Failed to create food item.";
//         notifyListeners();
//         return false;
//       }
//     } catch (e) {
//       _errorMessage = ErrorUtils.extractErrorMessage(e);
//       notifyListeners();
//       return false;
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
//
//   void resetMessages() {
//     _errorMessage = null;
//     _successMessage = null;
//     _createdFoodItemId = null;
//     notifyListeners();
//   }
// }