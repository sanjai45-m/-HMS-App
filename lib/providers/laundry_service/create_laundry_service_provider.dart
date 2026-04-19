import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/laundry_service/create_laundry_service_model.dart';
import '../login/refresh_token_provider.dart';

class CreateLaundryServiceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createLaundryService(CreateLaundryInvoiceModel model) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        debugPrint("CREATE LAUNDRY ERROR: $_errorMessage");
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryInvoice/CreateLaundryInvoice",
      );

      final requestBodyMap = model.toJson();
      final requestBodyJson = json.encode(requestBodyMap);

      debugPrint("CREATE LAUNDRY REQUEST URL: $url");
      debugPrint("CREATE LAUNDRY REQUEST BODY: $requestBodyJson");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          if (accessToken != null)
            "Authorization": "Bearer $accessToken",
        },
        body: requestBodyJson,
      );

      debugPrint("CREATE LAUNDRY RESPONSE STATUS: ${response.statusCode}");
      debugPrint("CREATE LAUNDRY RESPONSE BODY: ${response.body}");

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage =
            body['message'] ?? "Laundry invoice created successfully.";
        debugPrint("CREATE LAUNDRY SUCCESS: $_successMessage");
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to create laundry invoice.";
        debugPrint("CREATE LAUNDRY ERROR: $_errorMessage");
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint("CREATE LAUNDRY EXCEPTION: $e");
      debugPrint("CREATE LAUNDRY STACKTRACE: $stackTrace");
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

