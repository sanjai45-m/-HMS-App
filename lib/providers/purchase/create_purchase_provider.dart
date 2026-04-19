import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/purchase/create_purchase_request_model.dart';
import '../login/refresh_token_provider.dart';

class CreatePurchaseProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createPurchase(
    CreatePurchaseModel purchase,
    File? documentFile,
  ) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      Uri url = Uri.parse("${BaseUrl.apiUrl}Purchase/CreatePurchase");

      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $accessToken';

      request.fields.addAll({
        "PurchaseDate": purchase.purchaseDate,
        "PurchaseDetails": jsonEncode(
          purchase.purchaseDetails.map((e) => e.toJson()).toList(),
        ),
        "TotalCost": purchase.totalCost.toString(),
        "VendorId": purchase.vendorId.toString(),
        "SubTotal": purchase.subTotal.toString(),
        "DiscountPercentage": purchase.discountPercentage.toString(),
        "Notes": purchase.notes ?? '',
        "DueDate": purchase.dueDate,
        "UserId": purchase.userId.toString(),
        "PaymentMethod": purchase.paymentMethod,
        "PaidAmount": purchase.paidAmount.toString(),
      });

      if (documentFile != null) {
        final mimeType =
            lookupMimeType(documentFile.path) ?? 'application/octet-stream';
        final file = await http.MultipartFile.fromPath(
          'Documents',
          documentFile.path,
          contentType: MediaType.parse(mimeType),
        );
        request.files.add(file);
      }

      final response = await request.send();
      final responseString = await response.stream.bytesToString();
      final body = json.decode(responseString);

      if (response.statusCode == 200) {
        _successMessage = body['message'] ?? "Purchase created successfully.";
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create purchase.";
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

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
