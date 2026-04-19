import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/city/getall_cities_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllCitiesProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<CityData> _cities = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<CityData> get cities => _cities;

  Future<bool> fetchAllCities() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}City/getAllCities");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic>? cityListRaw =
        (body is Map<String, dynamic> && body['data'] != null)
            ? body['data'] as List<dynamic>
            : null;

        if (cityListRaw != null) {
          _cities = cityListRaw
              .map((e) => CityData.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _cities = [];
        }
        return true;
      } else {
        _errorMessage = body['message']
            ?? "Failed to fetch cities.";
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
    _cities = [];
    _errorMessage = null;
    notifyListeners();
  }
}
