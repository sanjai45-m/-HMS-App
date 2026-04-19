import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reports_model/ota_model.dart';
import '../login/refresh_token_provider.dart';

class OtaProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<OtaModel> _otas = [];
  OtaModel? _selectedOta;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<OtaModel> get otas => _otas;
  OtaModel? get selectedOta => _selectedOta;

  Future<bool> fetchOtaDropdown() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}Report/ota-dropdown");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic>? otaListRaw = (body is List<dynamic>) ? body : null;

        if (otaListRaw != null) {
          _otas = otaListRaw
              .map((e) => OtaModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _otas = [];
        }
        return true;
      } else {
        _errorMessage =
            (body is Map<String, dynamic> && body['message'] != null)
            ? body['message'] as String
            : "Failed to fetch OTAs.";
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

  void selectOta(OtaModel? ota) {
    _selectedOta = ota;
    notifyListeners();
  }

  void clearSelection() {
    _selectedOta = null;
    notifyListeners();
  }

  void clearData() {
    _otas = [];
    _selectedOta = null;
    _errorMessage = null;
    notifyListeners();
  }
}
