import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/booking_model.dart';
import '../login/refresh_token_provider.dart';

class CreateBookingProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  Future<bool> createBooking(
    BookingModel booking, {
    List<File>? documentFiles,
  }) async {
    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();

    if (!isTokenValid) {
      _errorMessage = 'Session expired. Please log in again.';
      notifyListeners();
      return false;
    }
    log('the payload is ${booking.toJson()}');

    final accessToken = await tokenService.storage.read(key: 'access_token');
    try {
      print(booking.toJson());
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/BookRoom");

      if (documentFiles != null && documentFiles.isNotEmpty) {
        final request = http.MultipartRequest('POST', url);
        request.headers['Authorization'] = 'Bearer $accessToken';

        final bookingJson = json.encode(booking.toJson());
        print("Json Request$bookingJson");
        request.fields['booking'] = bookingJson;
        print("Json Request 11" + bookingJson);

        for (final file in documentFiles) {
          final String? mimeType =
              lookupMimeType(file.path) ?? 'application/octet-stream';
          final mediaType = MediaType.parse(mimeType!);
          final multipartFile = await http.MultipartFile.fromPath(
            'documents',
            file.path,
            contentType: mediaType,
          );
          request.files.add(multipartFile);
        }

        final streamedResponse = await request.send();
        final responseString = await streamedResponse.stream.bytesToString();

        final body = responseString.isNotEmpty
            ? json.decode(responseString)
            : {};

        if (streamedResponse.statusCode == 200) {
          _successMessage = body['message'] ?? 'Booking created successfully.';
          return true;
        } else {
          _errorMessage = body['message'] ?? 'Failed to create booking.';
          return false;
        }
      } else {
        final requestBody = json.encode(booking.toJson());
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            "Authorization": "Bearer $accessToken",
          },
          body: requestBody,
        );

        final body = response.body.isNotEmpty ? json.decode(response.body) : {};

        if (response.statusCode == 200) {
          _successMessage = body['message'] ?? 'Booking created successfully.';
          return true;
        } else {
          _errorMessage = body['message'] ?? 'Failed to create booking.';
          return false;
        }
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
