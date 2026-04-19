import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/organization_model/create_organization_model.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class CreateOrganizationProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> CreateOrganization(OrganizationCreateModel model) async {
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

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${BaseUrl.apiUrl}Organization/CreateOrganization"),
      );
      request.headers['Authorization'] = 'Bearer $accessToken';
      request.headers['Content-Type'] = 'multipart/form-data';
      request.fields['ContactNo'] = model.contactNo.toString();
      request.fields['UserCount'] = model.userCount.toString();
      request.fields['DbName'] = model.dbName;
      request.fields['EndDate'] = model.endDate.toIso8601String();
      request.fields['BranchCount'] = model.branchCount.toString();
      request.fields['OrganizationType'] = model.organizationType;
      request.fields['StartDate'] = model.startDate.toIso8601String();
      request.fields['SocialMediaLink'] = model.socialMediaLink;
      request.fields['RoomCount'] = model.roomCount.toString();
      request.fields['Websiteurl'] = model.websiteUrl;
      request.fields['Email'] = model.email;
      request.fields['OrganizationName'] = model.organizationName;

      if (model.hotelLogo != null) {
        request.files.add(
          await http.MultipartFile.fromPath('HotelLogo', model.hotelLogo!.path),
        );
      } else {
        request.fields['HotelLogo'] = '';
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final responseModel = OrganizationCreateModel.fromJson(body);
        _successMessage = 'Organization Created Successfully';
        notifyListeners();
        return true;
      } else {
        print('Error Response: ${response.body}');
        print('Status Code: ${response.statusCode}');

        _errorMessage = body['message'];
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
