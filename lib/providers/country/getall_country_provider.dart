import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/country/getall_country_model.dart';
import '../login/refresh_token_provider.dart';

class GetAllCountriesProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<Country> _countries = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Country> get countries => _countries;

  /// Fetch all countries with states & cities
  Future<bool> fetchAllCountries() async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}Country/getAllCountries");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic>? countryListRaw =
        (body is Map<String, dynamic> && body['data'] != null)
            ? body['data'] as List<dynamic>
            : null;

        if (countryListRaw != null) {
          _countries = countryListRaw
              .map((e) => Country.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _countries = [];
        }
        return true;
      } else {
        _errorMessage = (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch countries.";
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
    _countries = [];
    _errorMessage = null;
    notifyListeners();
  }
}
