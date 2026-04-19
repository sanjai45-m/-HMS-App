// providers/organization/update_organization_provider.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/organization_model/update_organization_model.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class UpdateOrganizationProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updateOrganization(UpdateOrganizationModel model) async {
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

      // Create multipart request
      var request = http.MultipartRequest(
        'POST', // Typically PUT for updates
        Uri.parse("${BaseUrl.apiUrl}Organization/UpdateOrganization"),
      );

      // Add authorization header
      request.headers['Authorization'] = 'Bearer $accessToken';
      request.headers['Content-Type'] = 'multipart/form-data';

      // Add text fields
      request.fields['ContactNo'] = model.contactNo.toString();
      request.fields['UserCount'] = model.userCount.toString();
      request.fields['EndDate'] = model.endDate.toIso8601String();
      request.fields['BranchCount'] = model.branchCount.toString();
      request.fields['OrganizationType'] = model.organizationType;
      request.fields['OrganizationId'] = model.organizationId.toString();
      request.fields['RemoveLogo'] = model.removeLogo.toString();
      request.fields['StartDate'] = model.startDate.toIso8601String();
      request.fields['SocialMediaLink'] = model.socialMediaLink;
      request.fields['Status'] = model.status.toString();
      request.fields['RoomCount'] = model.roomCount.toString();
      request.fields['Websiteurl'] = model.websiteUrl;
      request.fields['Email'] = model.email;
      request.fields['OrganizationName'] = model.organizationName;

      // Add file only if provided and not marked for removal
      if (model.removeLogo) {
        // If removeLogo is true, don't send any file
        request.fields['HotelLogo'] = '';
      } else if (model.hotelLogo != null && await model.hotelLogo!.exists()) {
        // Add new logo file
        request.files.add(
          await http.MultipartFile.fromPath(
            'HotelLogo',
            model.hotelLogo!.path,
            filename: model.hotelLogo!.path.split('/').last,
          ),
        );
      } else {
        // Keep existing logo
        request.fields['HotelLogo'] = '';
      }

      // Send request and get response
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        final responseModel = UpdateOrganizationModel.fromApiResponse(
          responseBody,
        );
        _successMessage = 'Organization Updated Successfully';
        notifyListeners();
        return true;
      } else if (response.statusCode == 401) {
        _errorMessage = 'Unauthorized. Please log in again.';
        notifyListeners();
        return false;
      } else if (response.statusCode == 400) {
        final error = responseBody['errors'] ?? responseBody['message'];
        if (error is Map) {
          final firstError = error.values.first;
          _errorMessage = firstError is List
              ? firstError.first.toString()
              : firstError.toString();
        } else {
          _errorMessage = error?.toString() ?? 'Invalid request data';
        }
        notifyListeners();
        return false;
      } else if (response.statusCode == 404) {
        _errorMessage = 'Organization not found';
        notifyListeners();
        return false;
      } else {
        _errorMessage =
            responseBody['message'] ??
            responseBody['error'] ??
            'Failed to update organization. Status: ${response.statusCode}';
        notifyListeners();
        return false;
      }
    } catch (e) {
      print("Update Organization Exception: $e");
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
