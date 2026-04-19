import 'dart:convert';

import '../../core/utils/constant.dart';
import '../../providers/login/refresh_token_provider.dart';
import 'package:http/http.dart'as http;
class FrontofficeService {
  static const String baseUrl = BaseUrl.apiUrl;


  static Future<List<Map<String, dynamic>>> getAllroles() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final response = await http.get(
        Uri.parse('${baseUrl}User/GetAll'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      if (response.statusCode == 200) {
        final decodedData = json.decode(response.body);

        if (decodedData is List) {
          return List<Map<String, dynamic>>.from(decodedData);
        } else if (decodedData is Map && decodedData.containsKey('user')) {
          return List<Map<String, dynamic>>.from(decodedData['user']);
        } else {
          throw Exception('Unexpected JSON format');
        }
      } else {
        throw Exception('Failed to load. Status: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }}