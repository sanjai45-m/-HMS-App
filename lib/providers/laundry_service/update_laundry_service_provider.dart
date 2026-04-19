import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/laundry_service/update_laundry_service_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateLaundryServiceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updateLaundryService(UpdateLaundryInvoiceModel model) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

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
        "${BaseUrl.apiUrl}LaundryInvoice/UpdateLaundryInvoice",
      );

      final requestBodyMap = model.toJson();
      final requestBodyJson = json.encode(requestBodyMap);

      debugPrint("========== UPDATE LAUNDRY REQUEST ==========");
      debugPrint("URL: $url");
      debugPrint("REQUEST BODY:");
      debugPrint(requestBodyJson);

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null)
            "Authorization": "Bearer $accessToken",
        },
        body: requestBodyJson,
      );

      debugPrint("========== UPDATE LAUNDRY RESPONSE ==========");
      debugPrint("STATUS CODE: ${response.statusCode}");
      debugPrint("RESPONSE BODY:");
      debugPrint(response.body);

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage =
            body['message'] ?? "Laundry invoice updated successfully.";
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to update laundry invoice.";
        notifyListeners();
        return false;
      }
    } catch (e, stack) {
      debugPrint("========== UPDATE LAUNDRY ERROR ==========");
      debugPrint(e.toString());
      debugPrint(stack.toString());

      _errorMessage = ErrorUtils.extractErrorMessage(e);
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

