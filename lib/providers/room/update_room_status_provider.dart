// providers/room/update_room_status_provider.dart
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/room/update_room_status_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateRoomStatusProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  /// Update room status
  Future<bool> updateRoomStatus({
    required List<int> roomIds,
    required String roomStatus,
  }) async {
    print("Step 1: Starting updateRoomStatus function.");
    try {
      print("Step 2: Creating TokenService instance.");
      final tokenService = TokenService();
      print("Step 3: Ensuring access token is valid.");
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        print("Step 3a: Token is not valid. Setting error message.");
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      print("Step 4: Setting loading state to true and clearing messages.");
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      print("Step 5: Parsing the API URL.");
      final url = Uri.parse("${BaseUrl.apiUrl}Room/update-status");

      print(
        "Step 6: Creating the request object with roomIds: $roomIds and roomStatus: 2.",
      );
      final request = UpdateRoomStatusRequest(roomIds: roomIds, roomStatus: 2);

      print("Step 7: Making the HTTP POST request to $url.");
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );
      print(
        "Step 8: Received response with status code: ${response.statusCode}.",
      );

      print("Step 9: Decoding the response body.");
      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        print("Step 10a: Response status code is 200 (Success).");
        final responseModel = UpdateRoomStatusResponse.fromJson(body);
        _successMessage = responseModel.message;
        notifyListeners();
        return true;
      } else {
        print("Step 10b: Response status code is not 200 (Failure).");
        _errorMessage =
            (body is Map<String, dynamic> && body.containsKey('message'))
            ? body['message']
            : "Failed to update room status.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      print("Step CATCH: An error occurred: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      print("Step FINALLY: Setting loading state to false.");
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
