import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import 'package:http_parser/http_parser.dart';

import '../../models/ota_payment_track/create_ota_payment_track_model.dart';
import '../login/refresh_token_provider.dart';

class CreateOtaPaymentProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> createOtaPayment(
      CreateOtaPaymentModel payment,
      List<File> documents,
      ) async {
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
        "${BaseUrl.apiUrl}OTAPaymentTrack/CreateOTAPayment",
      );

      final request = http.MultipartRequest('POST', url);

      request.headers['Authorization'] = "Bearer $accessToken";

      request.fields['accountId'] = payment.accountId.toString();
      request.fields['source'] = payment.source;
      request.fields['paymentDate'] = payment.paymentDate;
      request.fields['amount'] = payment.amount.toString();
      request.fields['paymentType'] = payment.paymentType;
      request.fields['remarks'] = payment.remarks ?? '';

      if (documents.isNotEmpty) {
        for (int i = 0; i < documents.length; i++) {
          final file = documents[i];
          final mimeType =
              lookupMimeType(file.path) ?? 'application/octet-stream';

          final multipartFile = await http.MultipartFile.fromPath(
            'documents',
            file.path,
            contentType: MediaType.parse(mimeType),
          );

          request.files.add(multipartFile);
        }
      } else {
        request.files.add(
          http.MultipartFile.fromBytes(
            'documents',
            [],
            filename: 'placeholder',
          ),
        );
      }

      final response = await request.send();
      final responseString = await response.stream.bytesToString();
      final body = json.decode(responseString);

      if (response.statusCode == 200) {
        _successMessage =
            body['message'] ?? "OTA payment created successfully.";
        return true;
      } else {
        _errorMessage =
            body['message'] ?? "Failed to create OTA payment.";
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
