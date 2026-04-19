// providers/room_type/update_room_type_provider.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:hms_backoffice/models/room_type/update_room_type_model.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class UpdateRoomTypeProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> updateRoomType(UpdateRoomTypeModel roomType) async {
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

      final url = Uri.parse("${BaseUrl.apiUrl}RoomType/UpdateRoomType");

      final request = http.MultipartRequest('POST', url);

      if (accessToken != null) {
        request.headers['Authorization'] = 'Bearer $accessToken';
      }

      request.fields['RoomTypeID'] = roomType.RoomTypeID.toString();
      request.fields['BranchId'] = roomType.branchId.toString();
      request.fields['RoomTypeName'] = roomType.roomTypeName;
      request.fields['Description'] = roomType.description ?? '';
      request.fields['SquareFeet'] = roomType.squareFeet;
      request.fields['AdultCount'] = roomType.adultCount.toString();
      request.fields['ChildCount'] = roomType.childCount.toString();
      request.fields['BasePrice'] = roomType.basePrice.toString();
      request.fields['TaxJson'] = roomType.formatTaxJson(roomType.taxIds);
      request.fields['Status'] = roomType.status.toString();

      for (int i = 0; i < roomType.amenityIds.length; i++) {
        request.fields['AmenityIds[$i]'] = roomType.amenityIds[i].toString();
      }

      for (int i = 0; i < roomType.addOnIds.length; i++) {
        request.fields['AddOnIds[$i]'] = roomType.addOnIds[i].toString();
      }

      for (int i = 0; i < roomType.RoomImageIdstoDelete.length; i++) {
        request.fields['RoomImageIdstoDelete[$i]'] = roomType
            .RoomImageIdstoDelete[i]
            .toString();
      }

      if (roomType.images != null && roomType.images!.isNotEmpty) {
        for (int i = 0; i < roomType.images!.length; i++) {
          final File image = roomType.images![i];
          final String? mimeType = lookupMimeType(image.path) ?? 'image/jpeg';
          final mediaType = MediaType.parse(mimeType!);

          final multipartFile = await http.MultipartFile.fromPath(
            'Images',
            image.path,
            contentType: mediaType,
          );
          request.files.add(multipartFile);
        }
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final body = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _successMessage = (body is Map && body.containsKey('message'))
            ? body['message'] : "Room type updated successfully.";
        return true;
      } else {
        _errorMessage = (body is Map && body.containsKey('message'))
            ? body['message']
            : "Failed to update room type. Status: ${response.statusCode}";
        print(_errorMessage);
        print('The status code is ${response.statusCode}');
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
