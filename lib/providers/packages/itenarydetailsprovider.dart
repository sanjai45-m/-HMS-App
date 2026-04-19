import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../core/utils/constant.dart';
import '../../models/package/itinerary_package_model.dart';
import '../login/refresh_token_provider.dart';

class ItineraryDetailsProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  Future<bool> addItineraryDetails({
    required ItineraryPackageModel itineraryData,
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
      _successMessage = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}TouristPackage/AddDetailsIternary");
      final request = http.MultipartRequest('POST', url);

      debugPrint("Sending itinerary data: PackageId: ${itineraryData.PackageId}, "
          "Days: ${itineraryData.Day.length}, "
          "Headings: ${itineraryData.DayHeading.length}, "
          "Descriptions: ${itineraryData.DayDescription.length}, "
          "Images: ${itineraryData.ItineraryImage.length}");

      // Add headers
      request.headers['Authorization'] = 'Bearer $accessToken';
      request.headers['accept'] = '*/*';

      // Add PackageId (single value)
      request.fields['PackageId'] = itineraryData.PackageId.toString();

      // Add array fields
      for (int i = 0; i < itineraryData.Day.length; i++) {
        request.fields['Day[$i]'] = itineraryData.Day[i].toString();
      }

      for (int i = 0; i < itineraryData.DayHeading.length; i++) {
        request.fields['DayHeading[$i]'] = itineraryData.DayHeading[i];
      }

      for (int i = 0; i < itineraryData.DayDescription.length; i++) {
        request.fields['DayDescription[$i]'] = itineraryData.DayDescription[i];
      }

      for (int i = 0; i < itineraryData.ItineraryImage.length; i++) {
        final file = itineraryData.ItineraryImage[i];

        // Check if file exists
        if (!await file.exists()) {
          debugPrint("⚠️ Image file doesn't exist: ${file.path}");
          continue;
        }

        // Get file info
        final fileExtension = file.path.split('.').last.toLowerCase();
        final mimeType = _getMimeType(fileExtension);

        final String fieldName = 'ItineraryImage';

        final multipartFile = await http.MultipartFile.fromPath(
          fieldName,
          file.path,
          filename: 'itinerary_${itineraryData.PackageId}_${DateTime.now().millisecondsSinceEpoch}_$i.$fileExtension',
          contentType: MediaType.parse(mimeType),
        );

        request.files.add(multipartFile);
        debugPrint("✅ Added image $i: field='$fieldName', path=${file.path}, size=${file.lengthSync()} bytes");
      }

      // Debug: Print all fields
      debugPrint("📤 Itinerary Request Details:");
      debugPrint("  PackageId: ${itineraryData.PackageId}");
      debugPrint("  Days: ${itineraryData.Day}");
      debugPrint("  Headings: ${itineraryData.DayHeading}");
      debugPrint("  Descriptions: ${itineraryData.DayDescription}");
      debugPrint("  Total images to upload: ${request.files.length}");

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint("📥 Itinerary Response Status: ${response.statusCode}");
      debugPrint("📥 Itinerary Response Body: ${response.body}");

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = json.decode(response.body);
        _successMessage = body['message'] ?? "Itinerary added successfully!";

        // Log success details
        if (body is Map && body.containsKey('itinerary')) {
          debugPrint("✅ Itinerary created with images: ${body['itinerary']}");
        }

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        final body = json.decode(response.body);
        _errorMessage = body['message'] ??
            "Failed to add itinerary. Status: ${response.statusCode}";

        // Log detailed error
        debugPrint("❌ Itinerary upload failed: $_errorMessage");
        if (body is Map) {
          debugPrint("❌ Full error response: $body");
        }

        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = e.toString();
      _isLoading = false;
      debugPrint("❌ Exception adding itinerary: $e");
      debugPrint("❌ Stack trace: $stackTrace");
      notifyListeners();
      return false;
    }
  }

// Helper method to get MIME type
  String _getMimeType(String extension) {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'bmp':
        return 'image/bmp';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  } // Clear messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // Reset loading state
  void resetLoading() {
    _isLoading = false;
    notifyListeners();
  }
}
