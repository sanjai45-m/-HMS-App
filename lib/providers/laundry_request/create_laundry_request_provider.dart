import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundry_request/laundry_request_create_model.dart';
import '../../models/laundry_request/update_laundry_request_model.dart';
import '../login/refresh_token_provider.dart';

class CreateLaundryRequestProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  int? _createdLaundryRequestId;
  bool _isUpdateOperation = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  int? get createdLaundryRequestId => _createdLaundryRequestId;
  bool get isUpdateOperation => _isUpdateOperation;

  Future<bool> createLaundryRequest({
    required DateTime date,
    required DateTime? exceptedDeliveryDate,
    required int bookingRoomMapId,
    required int roomId,
    required int branchid,

    required String roomNo,
    required String guestName,
    required int contactNo,
    required String? remarks,
    required double subTotal,
    required List<LaundryProductDetail> laundryProductDetails,
    required List<LaundryTaxDetail> laundryTaxDetails,
    required double grandTotal,
  }) async {
    try {
      for (int i = 0; i < laundryProductDetails.length; i++) {
        final product = laundryProductDetails[i];
      }

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        _createdLaundryRequestId = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      _createdLaundryRequestId = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryRequest/CreateLaundryRequest",
      );

      final request = LaundryRequestCreateRequest(
        date: date,
        exceptedDeliveryDate: exceptedDeliveryDate,
        bookingRoomMapId: bookingRoomMapId,
        roomId: roomId,
        roomNo: roomNo,
        remarks: remarks,
        subTotal: subTotal,
        laundryProductDetails: laundryProductDetails,
        laundryTaxDetails: laundryTaxDetails,
        grandTotal: grandTotal,
        guestName: guestName,
        contactNo: contactNo,
        branchId: branchid,
      );

      final requestJson = request.toJson();
      print('The payload is ${requestJson}');
      final requestBody = json.encode(requestJson);

      print(requestBody);

      try {
        final encoder = JsonEncoder.withIndent('  ');
        print(encoder.convert(requestJson));
      } catch (e) {
        print('Could not format JSON: $e');
      }

      final stopwatch = Stopwatch()..start();
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );
      stopwatch.stop();

      final responseBody = response.body;
      print(responseBody);

      if (response.statusCode == 200) {
        String message = "Laundry request created successfully";
        int? requestId;

        try {
          final body = json.decode(responseBody);
          if (body is Map) {
            message = body['message'] ?? message;
            if (body.containsKey('laundryRequestId')) {
              requestId = body['laundryRequestId'] is int
                  ? body['laundryRequestId'] as int
                  : null;
            }
          }
        } catch (e) {
          print('[Laundry Provider] Failed to parse response body: $e');
        }

        print('[Laundry Provider] API Success: $message');
        if (requestId != null) {
          print(' [Laundry Provider] Created Laundry Request ID: $requestId');
        }

        _successMessage = message;
        _createdLaundryRequestId = requestId;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        print(' [Laundry Provider] HTTP Error ${response.statusCode}');
        String errorMsg = "Failed to create laundry request.";
        try {
          final body = json.decode(responseBody);
          if (body is Map) {
            errorMsg = body['message'] ?? body['error'] ?? errorMsg;
          }
        } catch (e) {
          // ignore
        }
        print(' [Laundry Provider] Error: $errorMsg');
        _errorMessage = errorMsg;
        _successMessage = null;
        _createdLaundryRequestId = null;
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      print('Exception: $e');
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      _createdLaundryRequestId = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateLaundryRequest({
    required DateTime date,
    required DateTime? exceptedDeliveryDate,
    required int bookingRoomMapId,
    required int roomId,
    required String roomNo,
    required String guestName,
    required int contactNo,
    required String? remarks,
    required double subTotal,
    required List<LaundryProductDetail> laundryProductDetails,
    required List<LaundryTaxDetail> laundryTaxDetails,
    required double grandTotal,
    required int laundryRequestId,
    List<int>? productIdsToDelete,
  }) async {
    try {
      _isUpdateOperation = true;

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        _createdLaundryRequestId = null;
        notifyListeners();
        print('❌ [Laundry Provider] Token validation failed');
        _isUpdateOperation = false;
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      _createdLaundryRequestId = null;
      notifyListeners();

      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryRequest/UpdateLaundryRequest",
      );

      final request = LaundryRequestUpdateRequest(
        date: date,
        exceptedDeliveryDate: exceptedDeliveryDate,
        bookingRoomMapId: bookingRoomMapId,
        roomId: roomId,
        roomNo: roomNo,
        remarks: remarks,
        subTotal: subTotal,
        laundryProductDetails: laundryProductDetails,
        laundryTaxDetails: laundryTaxDetails,
        grandTotal: grandTotal,
        guestName: guestName,
        contactNo: contactNo,
        laundryRequestId: laundryRequestId,
        productIdsToDelete: productIdsToDelete,
      );

      final requestJson = request.toJson();
      print('The payload is ${requestJson}');
      final requestBody = json.encode(requestJson);

      try {
        final encoder = JsonEncoder.withIndent('  ');
        print(encoder.convert(requestJson));
      } catch (e) {
        print('⚠️ Could not format JSON: $e');
      }

      final stopwatch = Stopwatch()..start();
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );
      stopwatch.stop();

      final responseBody = response.body;

      if (response.statusCode == 200) {
        String message = "Laundry request updated successfully";
        int? requestId;

        try {
          final body = json.decode(responseBody);
          if (body is Map) {
            message = body['message'] ?? message;
            if (body.containsKey('laundryRequestId')) {
              requestId = body['laundryRequestId'] is int
                  ? body['laundryRequestId'] as int
                  : null;
            }
          }
        } catch (e) {}

        _successMessage = message;
        _createdLaundryRequestId = requestId;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        String errorMsg = "Failed to update laundry request.";
        try {
          final body = json.decode(responseBody);
          if (body is Map) {
            errorMsg = body['message'] ?? body['error'] ?? errorMsg;
          }
        } catch (e) {}
        _errorMessage = errorMsg;
        _successMessage = null;
        _createdLaundryRequestId = null;
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      _createdLaundryRequestId = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      _isUpdateOperation = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    _createdLaundryRequestId = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }
}
