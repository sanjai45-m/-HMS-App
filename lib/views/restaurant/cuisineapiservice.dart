import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:hms_backoffice/models/restaurant_model/cuisine_type_model.dart';
import 'package:hms_backoffice/providers/login/refresh_token_provider.dart'
    show TokenService;
import 'package:http/http.dart' as http;
import 'dart:convert';

class CuisineApiService {
  static const String baseUrl = BaseUrl.apiUrl;

  // Method to get all cuisine details
  static Future<CuisineTypeModel> getAllCuisineDetails() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final response = await http.get(
        Uri.parse('${baseUrl}Restaurant/GetCuisines'),
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null) "Authorization": "Bearer $accessToken",
        },
      );

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        // Parse the response using CuisineTypeModel
        final Map<String, dynamic> responseData = json.decode(response.body);
        return CuisineTypeModel.fromJson(responseData);
      } else {
        throw Exception(
          'Failed to load cuisines. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Method to get only cuisineId and cuisineName
  static Future<List<Map<String, dynamic>>> getCuisineNameList() async {
    try {
      final CuisineTypeModel cuisineModel = await getAllCuisineDetails();

      // Extract only cuisineId and cuisineName from the data list
      if (cuisineModel.data != null) {
        return cuisineModel.data!.map((data) {
          return {'cuisineId': data.cuisineId, 'cuisineName': data.cuisineName};
        }).toList();
      } else {
        return [];
      }
    } catch (e) {
      throw Exception('Error getting cuisine list: $e');
    }
  }

  // Additional method to get active cuisines only
  static Future<List<Map<String, dynamic>>> getActiveCuisineList() async {
    try {
      final CuisineTypeModel cuisineModel = await getAllCuisineDetails();

      // Extract only active cuisines
      if (cuisineModel.data != null) {
        return cuisineModel.data!.where((data) => data.isActive == true).map((
          data,
        ) {
          return {
            'cuisineId': data.cuisineId,
            'cuisineName': data.cuisineName,
            'description': data.description,
          };
        }).toList();
      } else {
        return [];
      }
    } catch (e) {
      throw Exception('Error getting active cuisine list: $e');
    }
  }
}
