import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/dashboard/room_rate_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class RoomRateProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<RoomRate> _roomRates = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RoomRate> get roomRates => List.unmodifiable(_roomRates);

  Future<bool> fetchRoomRates({required BuildContext context,}) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _setLoading(true);
      _errorMessage = null;

      final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
        context,
        listen: false,
      );
      final branchId = selectedBranchProvider.selectedBranchId ?? "0";
      final url = Uri.parse("${BaseUrl.apiUrl}Dashboard/GetRoomRate?BranchId=$branchId",);

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      dynamic body;
      try {
        body = json.decode(response.body);
      } catch (e) {
        _errorMessage = 'Invalid response from server';
        return false;
      }

      if (response.statusCode == 200) {
        if (body is List) {
          _roomRates = roomRateListFromJsonList(body);
        }
        else if (body is Map<String, dynamic>) {
          if (body.containsKey('data') && body['data'] is List) {
            _roomRates = roomRateListFromJsonList(body['data'] as List<dynamic>);
          } else if (body.containsKey('result') && body['result'] is List) {
            _roomRates = roomRateListFromJsonList(body['result'] as List<dynamic>);
          } else {
            try {
              final maybeList = <dynamic>[];
              maybeList.add(body);
              _roomRates = roomRateListFromJsonList(maybeList);
            } catch (_) {
              _errorMessage = 'Unexpected response format';
              return false;
            }
          }
        } else {
          _errorMessage = 'Unexpected response format';
          return false;
        }

        notifyListeners();

        return true;
      } else {
        if (body is Map<String, dynamic>) {
          _errorMessage = body['message'] ??
              body['error'] ??
              (body['errors'] is Map ? body['errors'].toString() : null) ??
              'Failed to fetch room rates';
        } else {
          _errorMessage = response.reasonPhrase ?? 'Failed to fetch room rates';
        }
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearData() {
    _roomRates = [];
    _errorMessage = null;
    notifyListeners();
  }

  // small helper to avoid repeating notifyListeners + loading flag
  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
