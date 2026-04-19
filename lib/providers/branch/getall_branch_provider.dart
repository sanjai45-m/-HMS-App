import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/branch/getall_branch_details_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllBranchProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<BranchModel> _branches = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<BranchModel> get branches => _branches;

  Future<bool> fetchAllBranches() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}Branch/GetAllBranchDetails");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        List<dynamic> listJson = [];

        if (body is List) {
          listJson = body;
        } else if (body is Map<String, dynamic>) {
          if (body.containsKey('data') && body['data'] is List) {
            listJson = body['data'];
          } else if (body.containsKey('branches') && body['branches'] is List) {
            listJson = body['branches'];
          } else if (body.containsKey('branch') && body['branch'] is List) {
            listJson = body['branch'];
          } else {
            final firstList = body.values.firstWhere(
                  (v) => v is List,
              orElse: () => null,
            );
            if (firstList != null && firstList is List) listJson = firstList;
          }
        }

        _branches = listJson
            .map((e) => BranchModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch branches.";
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
    _branches = [];
    _errorMessage = null;
    notifyListeners();
  }
}
