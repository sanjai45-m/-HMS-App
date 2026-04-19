import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../core/utils/constant.dart';
import '../../../core/utils/error_utils.dart';
import '../../models/updaterate/bulk_update_rate_request.dart';
import '../../models/updaterate/update_rate_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateRateProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<UpdateRateResponse> _updateRates = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<UpdateRateResponse> get updateRates => _updateRates;

  /// Fetch all update rates
  Future<bool> fetchAllUpdateRates() async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}UpdateRate/GetAllUpdateRates");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic>? updateRateListRaw = body is List<dynamic>
            ? body
            : null;

        if (updateRateListRaw != null) {
          _updateRates = updateRateListRaw
              .map(
                (e) => UpdateRateResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList();
        } else {
          _updateRates = [];
        }
        notifyListeners();
        return true;
      } else {
        _errorMessage =
            (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to fetch update rates.";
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

  // Add this method to your UpdateRateProvider class
  Future<bool> updateRoomRate({
    required int roomTypeId,
    required double price,
    required DateTime date,
    required double discountPercentage,
  }) async {
    debugPrint("1. Starting updateRoomRate method...");
    debugPrint(
      "   - roomTypeId: $roomTypeId, price: $price, date: $date, discountPercentage: $discountPercentage",
    );
    try {
      final tokenService = TokenService();
      debugPrint("2. Checking token validity...");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        debugPrint(
          "   - Token is NOT valid. Setting error message and returning false.",
        );
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      debugPrint("   - Token is valid.");
      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      debugPrint("3. Set loading state to true and notified listeners.");

      final url = Uri.parse("${BaseUrl.apiUrl}UpdateRate/UpdateRate");
      debugPrint("4. API URL: $url");

      // Prepare the request body as per API requirement
      final requestBody = json.encode([
        {
          "roomTypeId": roomTypeId,
          "price": price,
          "date": date.toIso8601String(),
          "discountPercentage": discountPercentage,
        },
      ]);
      debugPrint("5. Prepared request body: $requestBody");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );
      debugPrint("6. Sent POST request to the API.");
      debugPrint("   - Response Status Code: ${response.statusCode}");

      final body = json.decode(response.body);
      debugPrint("7. Decoded response body: $body");

      if (response.statusCode == 200) {
        // Success - you might want to handle the response accordingly
        debugPrint(
          "8. Success (Status 200): Room rate updated successfully. Returning true.",
        );
        return true;
      } else {
        debugPrint(
          "8. Failure (Status ${response.statusCode}): Failed to update room rate.",
        );
        _errorMessage =
            (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to update room rate.";
        debugPrint("   - Error message set to: $_errorMessage");
        return false;
      }
    } catch (e) {
      debugPrint("9. An exception occurred in the try block.");
      debugPrint("   - Exception: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint("   - Error message set to: $_errorMessage");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      debugPrint(
        "10. Finally block: Set loading state to false and notified listeners.",
      );
    }
  }
// Add this method to your UpdateRateProvider class
  Future<bool> updateBulkRoomRate({
    required List<int> roomTypeIds,
    required bool isPercentage,
    required bool isIncrease,
    required double value,
    required double discount,
    required String remarks,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    debugPrint("1. Starting updateBulkRoomRate method...");
    debugPrint(
      "   - roomTypeIds: $roomTypeIds, isPercentage: $isPercentage, isIncrease: $isIncrease",
    );
    debugPrint(
      "   - value: $value, discount: $discount, remarks: $remarks",
    );
    debugPrint(
      "   - startDate: $startDate, endDate: $endDate",
    );

    try {
      final tokenService = TokenService();
      debugPrint("2. Checking token validity...");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        debugPrint(
          "   - Token is NOT valid. Setting error message and returning false.",
        );
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      debugPrint("   - Token is valid.");
      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      debugPrint("3. Set loading state to true and notified listeners.");

      final url = Uri.parse("${BaseUrl.apiUrl}UpdateRate/UpdateRatebulk");
      debugPrint("4. API URL: $url");

      // Prepare the request body
      final request = BulkUpdateRateRequest(
        roomTypeIds: roomTypeIds,
        isPercentage: isPercentage,
        isIncrease: isIncrease,
        value: value,
        discount: discount,
        remarks: remarks,
        startDate: startDate,
        endDate: endDate,
      );

      final requestBody = json.encode(request.toJson());
      debugPrint("5. Prepared request body: $requestBody");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );
      debugPrint("6. Sent POST request to the API.");
      debugPrint("   - Response Status Code: ${response.statusCode}");

      final body = json.decode(response.body);
      debugPrint("7. Decoded response body: $body");

      if (response.statusCode == 200) {
        // Success - you might want to handle the response accordingly
        debugPrint(
          "8. Success (Status 200): Bulk room rate updated successfully. Returning true.",
        );
        return true;
      } else {
        debugPrint(
          "8. Failure (Status ${response.statusCode}): Failed to update bulk room rate.",
        );
        _errorMessage =
        (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to update bulk room rate.";
        debugPrint("   - Error message set to: $_errorMessage");
        return false;
      }
    } catch (e) {
      debugPrint("9. An exception occurred in the try block.");
      debugPrint("   - Exception: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint("   - Error message set to: $_errorMessage");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      debugPrint(
        "10. Finally block: Set loading state to false and notified listeners.",
      );
    }
  }
  void clearData() {
    _updateRates = [];
    _errorMessage = null;
    notifyListeners();
  }

  // Helper method to get price for a specific room type on a specific date
  double getPriceForRoomTypeAndDate(int roomTypeId, DateTime date) {
    try {
      final room = _updateRates.firstWhere(
        (room) => room.roomTypeId == roomTypeId,
      );

      // Check if there's a modified rate for this specific date
      final modifiedRate = room.rateModified.firstWhere(
        (rate) => _isSameDate(rate.date, date),
        orElse: () => RateModified(
          roomTypeId: 0,
          roomTypeName: '',
          branchId: 0,
          branchName: '',
          price: 0.0,
          date: DateTime.now(),
          discountDetails: [],
        ),
      );

      // If modified rate exists for this date, check if there's discounted price
      if (modifiedRate.roomTypeId != 0) {
        // If discount details exist, return discounted price, otherwise return modified price
        if (modifiedRate.discountDetails.isNotEmpty) {
          return modifiedRate.discountDetails.first.discountedPrice;
        } else {
          return modifiedRate.price;
        }
      } else {
        // Return default price if no modified rate
        return room.defaultprice;
      }
    } catch (e) {
      return 0.0; // Return 0 if room type not found
    }
  }

  // Helper method to check if two dates are the same (ignoring time)
  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // Helper method to get discount percentage for a room type on a specific date
  double getDiscountForRoomTypeAndDate(int roomTypeId, DateTime date) {
    try {
      final room = _updateRates.firstWhere(
        (room) => room.roomTypeId == roomTypeId,
      );

      final modifiedRate = room.rateModified.firstWhere(
        (rate) => _isSameDate(rate.date, date),
        orElse: () => RateModified(
          roomTypeId: 0,
          roomTypeName: '',
          branchId: 0,
          branchName: '',
          price: 0.0,
          date: DateTime.now(),
          discountDetails: [],
        ),
      );

      // If modified rate exists and has discount details, return the discount percentage
      if (modifiedRate.roomTypeId != 0 &&
          modifiedRate.discountDetails.isNotEmpty) {
        return modifiedRate.discountDetails.first.discountPercentage;
      }

      return 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  // Helper method to get discount details for a room type on a specific date
  DiscountDetail? getDiscountDetailForRoomTypeAndDate(
    int roomTypeId,
    DateTime date,
  ) {
    try {
      final room = _updateRates.firstWhere(
        (room) => room.roomTypeId == roomTypeId,
      );

      final modifiedRate = room.rateModified.firstWhere(
        (rate) => _isSameDate(rate.date, date),
        orElse: () => RateModified(
          roomTypeId: 0,
          roomTypeName: '',
          branchId: 0,
          branchName: '',
          price: 0.0,
          date: DateTime.now(),
          discountDetails: [],
        ),
      );

      // Return the first discount detail if available
      if (modifiedRate.roomTypeId != 0 &&
          modifiedRate.discountDetails.isNotEmpty) {
        return modifiedRate.discountDetails.first;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // Helper method to check if a room has modified rate on a specific date
  bool hasModifiedRateOnDate(int roomTypeId, DateTime date) {
    try {
      final room = _updateRates.firstWhere(
        (room) => room.roomTypeId == roomTypeId,
      );

      return room.rateModified.any((rate) => _isSameDate(rate.date, date));
    } catch (e) {
      return false;
    }
  }

  // Helper method to get the base price for display (either default or modified base price)
  // Helper method to get the base price for display (either default or modified base price)
  double getBasePriceForDisplay(int roomTypeId, DateTime date) {
    try {
      final room = _updateRates.firstWhere(
        (room) => room.roomTypeId == roomTypeId,
      );

      final modifiedRate = room.rateModified.firstWhere(
        (rate) => _isSameDate(rate.date, date),
        orElse: () => RateModified(
          roomTypeId: 0,
          roomTypeName: '',
          branchId: 0,
          branchName: '',
          price: 0.0,
          date: DateTime.now(),
          discountDetails: [],
        ),
      );

      // If modified rate exists and has discount details, use the base price from discount details
      if (modifiedRate.roomTypeId != 0 &&
          modifiedRate.discountDetails.isNotEmpty) {
        return modifiedRate.discountDetails.first.basePrice;
      }

      // If modified rate exists but no discount details, use the room's default price as base
      // This is the key fix - we should show the original default price as base, not the modified price
      if (modifiedRate.roomTypeId != 0) {
        return room
            .defaultprice; // Return the room's default price, not the modified price
      }

      // Otherwise use default price
      return room.defaultprice;
    } catch (e) {
      return 0.0;
    }
  }
}
