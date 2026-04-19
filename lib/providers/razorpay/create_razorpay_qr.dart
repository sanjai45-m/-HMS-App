import 'package:flutter/cupertino.dart';
import 'package:hms_backoffice/core/utils/constant.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../login/refresh_token_provider.dart';
import 'package:flutter/foundation.dart';

class CreateRazorpayQrCodeProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  String? _qrId;
  String? _imageUrl;
  Map<String, dynamic>? _rawResponse;

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get qrId => _qrId;
  String? get imageUrl => _imageUrl;
  Map<String, dynamic>? get rawResponse => _rawResponse;

  Future<bool> createQrCode({
    required String name,
    required int amountInPaise,
  }) async {
    _isLoading = true;
    _error = null;
    _qrId = null;
    _imageUrl = null;
    _rawResponse = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _error = "Authentication failed";
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final url = Uri.parse("${BaseUrl.qrUrl}CreateQr");

      final payload = {
        "name": name,
        "amountInPaise": amountInPaise,
      };

      debugPrint("CreateQr payload: ${jsonEncode(payload)}");

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(payload),
      );

      debugPrint("CreateQr response: ${response.statusCode} -> ${response.body}");

      final data = json.decode(response.body);

      // after parsing response and setting _qrId/_imageUrl
      if (response.statusCode == 200 && data is Map<String, dynamic>) {
        _qrId = data['qrId']?.toString();
        _imageUrl = data['imageUrl']?.toString();
        _rawResponse = data;

        debugPrint('[CreateQr] success qrId=$_qrId imageUrl=$_imageUrl raw=${jsonEncode(_rawResponse)}'); // <-- add this

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = data["message"]?.toString() ?? "Failed to create QR code";
        debugPrint('[CreateQr] failed status=${response.statusCode} body=${response.body}'); // <-- add this
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }
}






