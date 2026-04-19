import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/user/createuser_model.dart';
import '../login/refresh_token_provider.dart';

class CreateUserProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createUser(CreateUserModel user, {File? profileImage}) async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}User/Create");
      final request = http.MultipartRequest('POST', url);

      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      request.fields['UserTypeId'] = user.userTypeId.toString();
      request.fields['UserName'] = user.userName;
      request.fields['Password'] = user.password;
      request.fields['Mail'] = user.mail;
      request.fields['OrganizationId'] = user.organizationId.toString();

      if (user.phone != null && user.phone!.isNotEmpty) {
        request.fields['Phone'] = user.phone!;
      }

      if (user.employeeId != null) {
        request.fields['EmployeeId'] = user.employeeId.toString();
      }

      if (user.branchIds.isNotEmpty) {
        request.fields['BranchIds'] = user.branchIds.join(',');
      }

      if (profileImage != null) {
        final String? mimeType = lookupMimeType(profileImage.path) ?? 'image/jpeg';
        final mediaType = MediaType.parse(mimeType!);

        final multipartFile = await http.MultipartFile.fromPath(
          'PackageImage',
          profileImage.path,
          contentType: mediaType,
        );
        request.files.add(multipartFile);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final body = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "User created successfully.";
        return true;
      } else {
        _errorMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "Failed to create user. Status: ${response.statusCode}";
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
