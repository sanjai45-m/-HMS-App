import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/laundry_service/update_received_item_model.dart';
import '../login/refresh_token_provider.dart';

class ReceiveLaundryItemsProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> receiveLaundryItems(
      List<ReceiveLaundryItemModel> items,
      ) async {
    try {
      final tokenService = TokenService();
      final isTokenValid =
      await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken =
      await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryInvoice/ReceiveItems",
      );

      final requestBodyJson = json.encode(
        items.map((e) => e.toJson()).toList(),
      );

      debugPrint("RECEIVE LAUNDRY REQUEST URL: $url");
      debugPrint("RECEIVE LAUNDRY REQUEST BODY: $requestBodyJson");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null)
            "Authorization": "Bearer $accessToken",
        },
        body: requestBodyJson,
      );

      debugPrint(
          "RECEIVE LAUNDRY RESPONSE STATUS: ${response.statusCode}");
      debugPrint(
          "RECEIVE LAUNDRY RESPONSE BODY: ${response.body}");

      dynamic body;
      try {
        body = json.decode(response.body);
      } catch (_) {
        body = null;
      }


      if (response.statusCode == 200) {
        _successMessage =
            body?['message'] ?? response.body ?? "Items received successfully.";
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            body?['message'] ?? response.body ?? "Failed to receive items.";
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint("RECEIVE LAUNDRY EXCEPTION: $e");
      debugPrint("RECEIVE LAUNDRY STACKTRACE: $stackTrace");
      notifyListeners();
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


