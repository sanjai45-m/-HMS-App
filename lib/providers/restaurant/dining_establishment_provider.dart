import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/restaurant/dining_establishment_model.dart';
import '../login/refresh_token_provider.dart';

class DiningEstablishmentRepository with ChangeNotifier {
  bool _isFetching = false;
  String? _fetchError;
  List<DiningEstablishment> _diningEstablishments = [];

  bool get isFetching => _isFetching;
  String? get fetchError => _fetchError;
  List<DiningEstablishment> get diningEstablishments => _diningEstablishments;

  /// Retrieve all dining establishment details
  Future<bool> retrieveAllEstablishmentDetails() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _fetchError =
            'Authentication session has expired. Please sign in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isFetching = true;
      _fetchError = null;
      notifyListeners();

      final endpoint = Uri.parse(
        "${BaseUrl.apiUrl}Restaurant/GetAllRestaurantDetails",
      );

      final apiResponse = await http.get(
        endpoint,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final responseBody = json.decode(apiResponse.body);

      if (apiResponse.statusCode == 200) {
        final List<dynamic>? establishmentListRaw =
            (responseBody is Map<String, dynamic> &&
                responseBody['data'] != null)
            ? responseBody['data'] as List<dynamic>
            : null;

        if (establishmentListRaw != null) {
          _diningEstablishments = establishmentListRaw
              .map(
                (e) => DiningEstablishment.fromJson(e as Map<String, dynamic>),
              )
              .toList();
        } else {
          _diningEstablishments = [];
        }
        return true;
      } else {
        _fetchError =
            (responseBody is Map<String, dynamic> &&
                responseBody.containsKey('message'))
            ? responseBody['message']
            : "Unable to retrieve establishment details at this time.";
        return false;
      }
    } catch (exception) {
      _fetchError = ErrorUtils.extractErrorMessage(exception);
      return false;
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  void clearStoredData() {
    _diningEstablishments = [];
    _fetchError = null;
    notifyListeners();
  }

  /// Find establishment by ID
  DiningEstablishment? findEstablishmentById(int establishmentId) {
    try {
      return _diningEstablishments.firstWhere(
        (establishment) => establishment.establishmentId == establishmentId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get establishments by status
  List<DiningEstablishment> getEstablishmentsByStatus(bool isActive) {
    return _diningEstablishments
        .where((establishment) => establishment.isActive == isActive)
        .toList();
  }
}
