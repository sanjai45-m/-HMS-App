import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundary_product/laundry_model.dart';
import '../login/refresh_token_provider.dart';

class LaundryProductProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isCreating = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isCreating => _isCreating;

  Future<LaundryResponse> createLaundryProduct({
    required String name,
    File? image, // Changed to optional
    required List<ServiceMap> serviceMaps,
    BuildContext? context,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        return LaundryResponse(
          status: false,
          message: 'Session expired. Please log in again.',
        );
      }

      // Remove the image null check since it's now optional
      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isCreating = true;
      _errorMessage = null;
      notifyListeners();

      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${BaseUrl.apiUrl}Laundry/create'),
      );

      // Add headers
      request.headers['Authorization'] = 'Bearer $accessToken';

      // Add image file only if provided
      if (image != null) {
        var imageStream = http.ByteStream(image.openRead());
        var imageLength = await image.length();

        var multipartFile = http.MultipartFile(
          'image',
          imageStream,
          imageLength,
          filename: image.path.split('/').last,
          contentType: MediaType('image', 'jpeg'),
        );
        request.files.add(multipartFile);
      }

      // Add other fields
      request.fields['Name'] = name;

      // Convert service maps to JSON string
      final serviceMapJson = jsonEncode(
          serviceMaps.map((map) => map.toJson()).toList()
      );
      request.fields['ServiceeMapJson'] = serviceMapJson;

      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        return LaundryResponse.fromJson(body);
      } else {
        _errorMessage = body['message'] ?? 'Failed to create laundry product';
        return LaundryResponse(
          status: false,
          message: _errorMessage!,
        );
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return LaundryResponse(
        status: false,
        message: _errorMessage!,
      );
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}