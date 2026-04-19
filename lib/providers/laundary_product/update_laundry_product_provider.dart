import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundary_product/update_laundry_product_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateLaundryProductProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<UpdateLaundryProductResponse> updateLaundryProduct({
    required int productId,
    required String name,
    required List<ServiceMapItem> serviceMap,
    required bool status,
    XFile? image,
  }) async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return UpdateLaundryProductResponse(
          status: false,
          message: _errorMessage!,
        );
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Laundry/Update");

      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $accessToken';

      final serviceMaps = serviceMap
          .map((item) => item.toServiceMap())
          .toList();
      final serviceMapJson = jsonEncode(serviceMaps);

      request.fields['productId'] = productId.toString();
      request.fields['Name'] = name;
      request.fields['ServiceeMapJson'] = serviceMapJson;
      request.fields['Status'] = status.toString();

      // Add image if provided
      if (image != null) {
        final imageBytes = await image.readAsBytes();
        final multipartFile = http.MultipartFile.fromBytes(
          'Image',
          imageBytes,
          filename: image.name.split('/').last,
          contentType: MediaType('image', 'jpeg'),
        );
        request.files.add(multipartFile);
      }

      print('Request Body: ${request.fields}');
      print('Request Files:');
      print(request.fields['ServiceeMapJson']);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final updateResponse = UpdateLaundryProductResponse.fromJson(body);

        if (updateResponse.status) {
          _successMessage = updateResponse.message.isNotEmpty
              ? updateResponse.message
              : "Laundry product updated successfully!";
        } else {
          _errorMessage = updateResponse.message.isNotEmpty
              ? updateResponse.message
              : "Failed to update laundry product";
        }

        _isLoading = false;
        notifyListeners();
        return updateResponse;
      } else {
        final body = json.decode(response.body);
        _errorMessage =
            body['message'] ??
            body['Message'] ??
            "Failed to update laundry product. Status: ${response.statusCode}";
        _isLoading = false;
        notifyListeners();
        return UpdateLaundryProductResponse(
          status: false,
          message: _errorMessage!,
        );
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return UpdateLaundryProductResponse(
        status: false,
        message: _errorMessage!,
      );
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
