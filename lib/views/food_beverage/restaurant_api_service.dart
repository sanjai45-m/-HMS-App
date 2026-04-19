import 'dart:convert';

import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/food/food_item_model.dart';
import 'package:hms_backoffice/providers/login/refresh_token_provider.dart'
    show TokenService;
import 'package:http/http.dart' as http;

class RestaurantApiService {
  static const String baseUrl = BaseUrl.apiUrl;

  static Future<List<Restaurant>> getAllRestaurantDetails() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final response = await http.get(
        Uri.parse('${baseUrl}Restaurant/GetAllRestaurantDetails'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);

        final List<Restaurant> restaurants = responseData.map((item) {
          return Restaurant.fromJson(item as Map<String, dynamic>);
        }).toList();

        return restaurants;
      } else {
        throw Exception(
          'Failed to load restaurants. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getRestaurantIdNameList() async {
    try {
      final restaurants = await getAllRestaurantDetails();
      final activeRestaurants = restaurants
          .where((restaurant) => restaurant.status)
          .toList();

      return activeRestaurants.map((restaurant) {
        return {
          'restaurantId': restaurant.restaurantId,
          'restaurantName': restaurant.restaurantName,
        };
      }).toList();
    } catch (e) {
      throw Exception('Error getting restaurant list: $e');
    }
  }
}
