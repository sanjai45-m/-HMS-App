import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/state/getall_state_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllStatesProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<StateData> _states = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<StateData> get states => _states;

  /// Fetch all states
  Future<bool> fetchAllStates() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}State/getAllStates");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic>? stateListRaw =
        (body is Map<String, dynamic> && body['data'] != null)
            ? body['data'] as List<dynamic>
            : null;

        if (stateListRaw != null) {
          _states = stateListRaw
              .map((e) => StateData.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _states = [];
        }
        return true;
      } else {
        _errorMessage =
        (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch states.";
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
    _states = [];
    _errorMessage = null;
    notifyListeners();
  }
}
