import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../models/user/updateuser_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateUserProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Updates a user with form-data. Returns true on success, false on failure.
  Future<bool> updateUser(
    int userId,
    UpdateUserModel user, {
    File? profileImage,
  }) async {
    try {
      print('=== UPDATE USER DEBUG ===');
      print('User ID: $userId');
      print('User Type ID: ${user.userTypeId}');
      print('User Name: ${user.userName}');
      print('Email: ${user.mail}');
      print('Organization ID: ${user.organizationId}');
      print('Branch IDs: ${user.branchIds}');
      print('Status: ${user.status}');
      print('Phone: ${user.phone}');
      print('Employee ID: ${user.employeeId}');
      print('Profile Image: ${profileImage?.path}');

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

      final url = Uri.parse("${BaseUrl.apiUrl}User/Update");

      print('API URL: $url');

      // Create multipart request
      final request = http.MultipartRequest('POST', url);

      // Add headers
      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      // Add form fields from the model
      final formFields = user.toFormFields();
      formFields.forEach((key, value) {
        request.fields[key] = value;
      });

      // Add profile image if provided
      if (profileImage != null && await profileImage.exists()) {
        final String? mimeType =
            lookupMimeType(profileImage.path) ?? 'image/jpeg';
        final mediaType = MediaType.parse(mimeType!);

        final multipartFile = await http.MultipartFile.fromPath(
          'Image', // Backend expected key for the image file
          profileImage.path,
          contentType: mediaType,
        );
        request.files.add(multipartFile);
        print('Added image file: ${profileImage.path}');
      } else {
        print('No image file provided or file does not exist');
      }

      // Print request details for debugging
      print('Request fields: ${request.fields}');
      print('Request files: ${request.files.length}');

      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        _successMessage = body['message'] ?? 'User updated successfully';
        return true;
      } else {
        final body = json.decode(response.body);
        // Try to get more detailed error information
        _errorMessage =
            body['detail'] ??
            body['message'] ??
            body['title'] ??
            'Failed to update user. Status: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      print('Exception in updateUser: $e');
      _errorMessage = 'Error updating user: $e';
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
