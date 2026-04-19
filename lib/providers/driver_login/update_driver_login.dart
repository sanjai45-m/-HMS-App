import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/driver_login/update_driver_login_model.dart';
import '../login/refresh_token_provider.dart';

class UpdateDriverLogProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isSuccess = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;

  Future<bool> updateDriverLog({
    required int driverLogId,
    required String actionType,
    DateTime? returnedTime,
    DateTime? parkedTime,
    required List<DriverLogDescription> driverLogDescriptions,
  }) async {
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
      _isSuccess = false;
      notifyListeners();

      final updateData = UpdateDriverLog(
        driverLogId: driverLogId,
        actionType: actionType,
        returnedTime: returnedTime,
        parkedTime: parkedTime,
        driverLogDescriptions: driverLogDescriptions,
      );

      log('Updating driver log payload: ${updateData.toJson()}');

      final url = Uri.parse("${BaseUrl.apiUrl}DriverLogin/UpdateDriverLogLog");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(updateData.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _isSuccess = true;
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to update driver log.";
        _isSuccess = false;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isSuccess = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<DriverLogImage>> convertFilesToDriverLogImages(List<File> files) async {
    final List<DriverLogImage> images = [];

    for (final file in files) {
      final bytes = await file.readAsBytes();
      final base64String = base64Encode(bytes);
      String extension = path.extension(file.path).toLowerCase();
      String mimeType;

      switch (extension) {
        case '.jpg':
        case '.jpeg':
          mimeType = 'image/jpeg';
          break;
        case '.png':
          mimeType = 'image/png';
          break;
        case '.pdf':
          mimeType = 'application/pdf';
          break;
        case '.doc':
          mimeType = 'application/msword';
          break;
        case '.docx':
          mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
          break;
        default:
          mimeType = 'application/octet-stream';
      }

      final fullBase64 = 'data:$mimeType;base64,$base64String';
      images.add(DriverLogImage(
        docId: 0, // New documents have ID 0
        document: fullBase64,
      ));
    }

    return images;
  }

  // Helper method to create a DriverLogDescription
  DriverLogDescription createDriverLogDescription({
    required bool isDamaged,
    String? description,
    List<DriverLogImage>? driverLogsImages,
    List<int>? docIdsToDelete,
  }) {
    return DriverLogDescription(
      isDamaged: isDamaged,
      description: description,
      driverLogsImages: driverLogsImages,
      docIdsToDelete: docIdsToDelete,
    );
  }

  // Helper method to create a DriverLogImage
  DriverLogImage createDriverLogImage({
    int? docId,
    String? document,
  }) {
    return DriverLogImage(
      docId: docId,
      document: document,
    );
  }

  void clearState() {
    _isLoading = false;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();
  }
}