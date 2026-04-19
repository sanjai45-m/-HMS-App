import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/reservation/create_reservation_request.dart';
import '../login/refresh_token_provider.dart';

class ReservationCreationProvider with ChangeNotifier {
  bool _isCreatingReservation = false;
  String? _creationErrorMessage;
  String? _creationSuccessMessage;

  bool get isCreatingReservation => _isCreatingReservation;
  String? get creationErrorMessage => _creationErrorMessage;
  String? get creationSuccessMessage => _creationSuccessMessage;

  void clearMessages() {
    _creationErrorMessage = null;
    _creationSuccessMessage = null;
    notifyListeners();
  }

  Future<bool> submitReservationCreation(
    ReservationRequestModel reservationRequest, {
    List<File>? guestDocumentFiles,
  }) async {
    print('Submitting reservation with data:');
    print(json.encode(reservationRequest.toJson()));
    print('Guest document files: $guestDocumentFiles');

    final tokenService = TokenService();
    final isTokenValid = await tokenService.ensureValidAccessToken();

    if (!isTokenValid) {
      _creationErrorMessage = 'Session expired. Please log in again.';
      notifyListeners();
      return false;
    }

    final accessToken = await tokenService.storage.read(key: 'access_token');

    try {
      _isCreatingReservation = true;
      _creationErrorMessage = null;
      _creationSuccessMessage = null;
      notifyListeners();

      final Uri apiEndpoint = Uri.parse("${BaseUrl.apiUrl}Booking/BookRoom");

      if (guestDocumentFiles != null && guestDocumentFiles.isNotEmpty) {
        final multipartRequest = http.MultipartRequest('POST', apiEndpoint);
        multipartRequest.fields['booking'] = json.encode(
          reservationRequest.toJson(),
        );

        for (final documentFile in guestDocumentFiles) {
          final String? fileMimeType =
              lookupMimeType(documentFile.path) ?? 'application/octet-stream';
          final mediaTypeInfo = MediaType.parse(fileMimeType!);
          final filePart = await http.MultipartFile.fromPath(
            'documents',
            documentFile.path,
            contentType: mediaTypeInfo,
          );
          multipartRequest.files.add(filePart);
        }

        final streamedApiResponse = await multipartRequest.send();
        final responseContent = await streamedApiResponse.stream
            .bytesToString();
        print('API Response Status: ${streamedApiResponse.statusCode}');
        print('API Response Content: $responseContent');

        final responseData = responseContent.isNotEmpty
            ? json.decode(responseContent)
            : {};

        if (streamedApiResponse.statusCode == 200 ||
            streamedApiResponse.statusCode == 201) {
          _creationSuccessMessage =
              responseData['message'] ?? 'Reservation created successfully.';
          return true;
        } else {
          _creationErrorMessage = responseData['message'] ?? '';
          print('API Error Response: $_creationErrorMessage');
          return false;
        }
      } else {
        final apiResponse = await http.post(
          apiEndpoint,
          headers: {
            'Content-Type': 'application/json',
            "Authorization": "Bearer $accessToken",
          },
          body: json.encode(reservationRequest.toJson()),
        );

        print('API Response Status: ${apiResponse.statusCode}');
        print('API Response Content: ${apiResponse.body}');

        final responseData = apiResponse.body.isNotEmpty
            ? json.decode(apiResponse.body)
            : {};

        if (apiResponse.statusCode == 200 || apiResponse.statusCode == 201) {
          _creationSuccessMessage =
              responseData['message'] ?? 'Reservation created successfully.';
          return true;
        } else {
          _creationErrorMessage =
              responseData['message'] ?? 'Failed to create reservation.';
          print('API Error Response: $_creationErrorMessage');
          return false;
        }
      }
    } catch (exception) {
      _creationErrorMessage = ErrorUtils.extractErrorMessage(exception);
      print('Exception in submitReservationCreation: $_creationErrorMessage');
      return false;
    } finally {
      _isCreatingReservation = false;
      notifyListeners();
    }
  }
}
