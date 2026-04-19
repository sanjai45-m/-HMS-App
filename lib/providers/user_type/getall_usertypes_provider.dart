import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/user_type/getall_user_type_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllUserTypesProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<UserTypeModel> _userTypes = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<UserTypeModel> get userTypes => _userTypes;

  /// Fetch all user types. Returns true on success, false on failure.
  Future<bool> fetchAllUserTypes({int? organizationId}) async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}UserType/GetAll");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        if (body is Map<String, dynamic> && body.containsKey('userType')) {
          final listJson = body['userType'] as List<dynamic>;
          _userTypes = listJson
              .map((e) => UserTypeModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _userTypes = [];
        }
        return true;
      } else {
        _errorMessage = (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch user types.";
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
    _userTypes = [];
    _errorMessage = null;
    notifyListeners();
  }
}
