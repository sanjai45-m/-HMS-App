import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/booking/update_booking_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateBookingProvider with ChangeNotifier {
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

  Future<bool> updateBooking(
    UpdateBookingModel booking, {
    List<File>? documentFiles,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      final Uri url = Uri.parse("${BaseUrl.apiUrl}Booking/UpdateBooking");
      print('Update Booking API URL: $url');

      if (documentFiles != null && documentFiles.isNotEmpty) {
        final request = http.MultipartRequest('POST', url);
        request.headers["Authorization"] = "Bearer $accessToken";
        final bookingJson = json.encode(booking.toJson());
        request.fields['booking'] = bookingJson;
        print(
          'Update Booking Multipart Request Body (booking field): $bookingJson',
        );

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

        print('Update Booking Status code: ${streamedResponse.statusCode}');
        print('Update Booking Raw response: $responseString');

        final body = responseString.isNotEmpty
            ? json.decode(responseString)
            : {};

        if (streamedResponse.statusCode == 200 ||
            streamedResponse.statusCode == 201) {
          _successMessage = body['message'] ?? 'Booking updated successfully.';
          return true;
        } else {
          _errorMessage = body['message'] ?? 'Failed to update booking.';
          print('Update Booking Backend returned error: $_errorMessage');
          return false;
        }
      } else {
        // Use regular JSON request if no documents
        final requestBody = json.encode(booking.toJson());
        print('Update Booking Request Body: $requestBody');
        final response = await http.post(
          url,
          headers: {
            'Content-Type': 'application/json',
            "Authorization": "Bearer $accessToken",
          },
          body: requestBody,
        );

        print('Update Booking Status code: ${response.statusCode}');
        print('Update Booking Raw response: ${response.body}');

        final body = response.body.isNotEmpty ? json.decode(response.body) : {};

        if (response.statusCode == 200 || response.statusCode == 201) {
          _successMessage = body['message'] ?? 'Booking updated successfully.';
          return true;
        } else {
          _errorMessage = body['message'] ?? 'Failed to update booking.';
          print('Update Booking Backend returned error: $_errorMessage');
          return false;
        }
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      print('Exception in updateBooking: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Helper method to create UpdateBookingModel from existing booking data
  UpdateBookingModel createUpdateModel({
    required int bookingId,
    required int branchId,
    required int totalAdultCount,
    required int totalChildCount,
    required int totalNoOfRooms,
    required int noOfDays,
    required String source,
    required List<UpdateRoomDetail> roomDetails,
    required List<UpdateCustomerDetail> customerDetails,
    required double subTotal,
    required double grandTotal,
    required double discountPercentage,
    required String specialRequest,
    required double totalPaid,
    String? bookedBy,
    String? paymentType,
    String? paymentStatus,
    String? billTo,
    String? razorpayOrderId,
    String? razorpayPaymentId,
    String? razorpaySignature,
    bool status = true,
    bool isCheckedIn = false,
    DateTime? checkedInDate,
    DateTime? checkedOutDate,
  }) {
    return UpdateBookingModel(
      bookingId: bookingId,
      branchId: branchId,
      totalAdultCount: totalAdultCount,
      totalChildCount: totalChildCount,
      totalNoOfRooms: totalNoOfRooms,
      noOfDays: noOfDays,
      source: source,
      roomDetails: roomDetails,
      customerDetails: customerDetails,
      subTotal: subTotal,
      grandTotal: grandTotal,
      discountPercentage: discountPercentage,
      specialRequest: specialRequest,
      totalPaid: totalPaid,
      bookedBy: bookedBy,
      paymentType: paymentType,
      paymentStatus: paymentStatus,
      billTo: billTo,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
      status: status,
      isCheckedIn: isCheckedIn,
      checkInDate: checkedInDate!,
      checkOutDate: checkedOutDate!,
    );
  }
}
