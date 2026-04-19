import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/stay_view/check_availablity_bybranch_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class CheckAvailablityBybranchProvider with ChangeNotifier {
  String? _error;
  bool _isLoading = false;
  String? _successMessage;
  bool _isAvailable = false;
  CheckAvailabilityByBranchResponseModel? _availabilityData;

  bool get isLoading => _isLoading;
  bool get hasError => _error != null;
  String? get error => _error;
  String? get successMessage => _successMessage;
  bool get isAvailable => _isAvailable;
  CheckAvailabilityByBranchResponseModel? get availabilityData => _availabilityData;

  Future<bool> checkAvailabilityByBranch(
    DateTime checkInDate,
    DateTime checkOutDate, {
    required BuildContext context,
  }) async {
    try {
      debugPrint("🔹 API START: CheckAvailabilityByBranch");

      final tokenService = TokenService();
      debugPrint("🔹 Checking access token validity...");
      final isTokenValid = await tokenService.ensureValidAccessToken();
      debugPrint("🔹 Token valid: $isTokenValid");

      if (!isTokenValid) {
        debugPrint("❌ Token invalid. API aborted.");
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');
      debugPrint("🔹 Access Token fetched");

      _isLoading = true;
      _error = null;
      notifyListeners();

      final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
        context,
        listen: false,
      );
      final branchId = selectedBranchProvider.selectedBranchId ?? "0";
      debugPrint("🔹 Branch ID: $branchId");

      final dateFormat = DateFormat("yyyy-MM-dd'T'HH:mm:ss");
      final formattedCheckInDate = dateFormat.format(checkInDate);
      final formattedCheckOutDate = dateFormat.format(checkOutDate);

      debugPrint("🔹 Check-in Date: $formattedCheckInDate");
      debugPrint("🔹 Check-out Date: $formattedCheckOutDate");

      final url = Uri.parse(
        "${BaseUrl.apiUrl}UpdateRate/CheckAvailablityByBranch"
        "?BranchId=$branchId"
        "&CheckInDate=$formattedCheckInDate"
        "&CheckOutDate=$formattedCheckOutDate",
      );

      debugPrint("🔹 API URL: $url");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
      );

      debugPrint("🔹 Status Code: ${response.statusCode}");
      debugPrint("🔹 Raw Response Body: ${response.body}");

      _isLoading = false;

      final responseData = json.decode(response.body);
      debugPrint("🔹 Parsed Response: $responseData");

      if (response.statusCode == 200) {
        _isAvailable = responseData['isAvailable'] ?? false;
        _availabilityData = CheckAvailabilityByBranchResponseModel.fromJson(
          responseData,
        );
        _successMessage = "Availability checked successfully!";

        debugPrint("✅ Availability: $_isAvailable");
        notifyListeners();
        return true;
      } else {
        _error =
            responseData['message'] ?? "Failed to check availability by branch";

        debugPrint("❌ API Error: $_error");
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      _isLoading = false;
      _error = ErrorUtils.extractErrorMessage(e.toString());

      debugPrint("🔥 Exception occurred: $e");
      debugPrint("🔥 StackTrace: $stackTrace");

      notifyListeners();
      return false;
    } finally {
      debugPrint("🔹 API END: CheckAvailabilityByBranch");
    }
  }

  void resetAvailability() {
    debugPrint("🔄 Resetting availability state");

    _isAvailable = false;
    _successMessage = null;
    _error = null;
    _availabilityData = null;
    notifyListeners();
  }
}
