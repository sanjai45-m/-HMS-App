import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/restaurant_model/update_restaurant_model.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class UpdateRestaurantProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> UpdateRestaurant(
    UpdateRestaurantModel restaurant,
    int? restaurantid,
    List<File>? images,
  ) async {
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
      _successMessage = null;
      notifyListeners();

      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          "${BaseUrl.apiUrl}Restaurant/UpdateRestaurant?restaurantId=$restaurantid",
        ),
      );

      request.headers['accept'] = '*/*';
      request.headers['Authorization'] = 'Bearer $accessToken';

      request.fields['BreakfastEnd'] = restaurant.breakfastEnd;
      request.fields['BuffetStart'] = restaurant.buffetStart;
      request.fields['OperatingDaysJson'] = restaurant.operatingDaysJson;
      request.fields['HasRoomService'] = restaurant.hasRoomService.toString();

      for (int i = 0; i < restaurant.restaurantTypeIds.length; i++) {
        request.fields['RestaurantTypeIds[$i]'] = restaurant
            .restaurantTypeIds[i]
            .toString();
      }

      request.fields['ClosingTime'] = restaurant.closingTime;
      request.fields['OpeningTime'] = restaurant.openingTime;
      request.fields['BreakfastStart'] = restaurant.breakfastStart;
      request.fields['RestaurantName'] = restaurant.restaurantName;
      request.fields['DinnerEnd'] = restaurant.dinnerEnd;
      request.fields['MobileNumber'] = restaurant.mobileNumber;
      request.fields['DinnerStart'] = restaurant.dinnerStart;
      request.fields['LunchEnd'] = restaurant.lunchEnd;
      request.fields['Status'] = restaurant.status.toString();

      for (int i = 0; i < restaurant.cuisineIds.length; i++) {
        request.fields['CuisineIds[$i]'] = restaurant.cuisineIds[i].toString();
      }

      request.fields['LunchStart'] = restaurant.lunchStart;
      request.fields['BuffetEnd'] = restaurant.buffetEnd;
      request.fields['HasBuffet'] = restaurant.hasBuffet.toString();
      request.fields['Email'] = restaurant.email;
      request.fields['Description'] = restaurant.description;
      request.fields['BranchId'] = restaurant.branchId.toString();




      if (restaurant.deleteImageIds.isNotEmpty) {
        for (int i = 0; i < restaurant.deleteImageIds.length; i++) {
          request.fields['DeleteImageIds[$i]'] = restaurant.deleteImageIds[i]
              .toString();
        }
      } else {
        request.fields['DeleteImageIds'] = '0';
      }

      if (images != null && images.isNotEmpty) {
        for (var file in images) {
          String? mimeType =
              lookupMimeType(file.path) ?? 'application/octet-stream';
          var multipartFile = await http.MultipartFile.fromPath(
            'Images',
            file.path,
            contentType: MediaType.parse(mimeType),
          );
          request.files.add(multipartFile);
        }
      }
_printMultipartPayload(request);
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _successMessage = 'Restaurant Updated Successfully';
        notifyListeners();
        return true;
      } else {
        String errorMsg =
            "Failed to update Restaurant. Status: ${response.statusCode}";
        if (body is Map<String, dynamic>) {
          errorMsg = body['message'] ?? body['title'] ?? errorMsg;
        }

        _errorMessage = errorMsg;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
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
  void _printMultipartPayload(http.MultipartRequest request) {
    debugPrint("=========== MULTIPART PAYLOAD ===========");
    debugPrint("URL: ${request.url}");

    debugPrint("\n--- HEADERS ---");
    request.headers.forEach((key, value) {
      debugPrint("$key : $value");
    });

    debugPrint("\n--- FIELDS ---");
    request.fields.forEach((key, value) {
      debugPrint("$key : $value");
    });

    debugPrint("\n--- FILES ---");
    for (var file in request.files) {
      debugPrint("Field Name : ${file.field}");
      debugPrint("File Name  : ${file.filename}");
      debugPrint("ContentType: ${file.contentType}");
      debugPrint("Length     : ${file.length}");
      debugPrint("------------------------------");
    }

    debugPrint("=========== END PAYLOAD ===========");
  }

}
