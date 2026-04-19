import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/amenity/update_amenity_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateAmenityProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Updates an amenity with form-data. Returns true on success, false on failure.
  Future<bool> updateAmenity({
    required int amenityId,
    required UpdateAmenityModel amenity,
    File? amenityImage,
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

      final url = Uri.parse(
        "${BaseUrl.apiUrl}Amenity/UpdateAmenity/$amenityId",
      );

      // Create multipart request
      final request = http.MultipartRequest('POST', url);

      // Add headers
      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      // Add form fields
      request.fields['AmenityName'] = amenity.amenityName;
      request.fields['Description'] = amenity.description;
      request.fields['Status'] = amenity.status.toString();

      // Add amenity image if provided
      if (amenityImage != null) {
        final String? mimeType =
            lookupMimeType(amenityImage.path) ?? 'image/jpeg';
        final mediaType = MediaType.parse(mimeType!);

        final multipartFile = await http.MultipartFile.fromPath(
          'AmenityImage', // Backend expected key for the image file
          amenityImage.path,
          contentType: mediaType,
        );
        request.files.add(multipartFile);
      }

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final body = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final updateResponse = UpdateAmenityResponse.fromJson(body);
        _successMessage = updateResponse.message;
        return true;
      } else {
        _errorMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "Failed to update amenity. Status: ${response.statusCode}";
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
