import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/organization/getall_organizations_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllOrganizationsProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<OrganizationModel> _organizations = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<OrganizationModel> get organizations => _organizations;
  Future<bool> fetchAllOrganizations({int? organizationId}) async {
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
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Organization/GetAllOrganizations");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        List<dynamic>? orgListRaw;
        
        if (body is List<dynamic>) {
          orgListRaw = body;
        } else if (body is Map<String, dynamic>) {
          orgListRaw = body['organization'] ?? body['organizations'] ?? body['data'];
          if (orgListRaw is! List<dynamic>) {
            orgListRaw = null;
          }
        }

        if (orgListRaw != null) {
          _organizations = orgListRaw
              .map((e) {
                try {
                  final org = OrganizationModel.fromJson(e as Map<String, dynamic>);
                  return org;
                } catch (error) {
                  return null;
                }
              }).whereType<OrganizationModel>().toList();
          if (_organizations.isNotEmpty) {}
        } else {
          if (body is Map<String, dynamic>) {
          }
          _organizations = [];
        }
        return true;
      } else {
        _errorMessage = (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch organizations.";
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

  void clearData() {
    _organizations = [];
    _errorMessage = null;
    notifyListeners();
  }
}
