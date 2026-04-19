import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:hms_backoffice/models/item/update_item_request.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class UpdateItemProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMessage = msg;
    notifyListeners();
  }

  void _setSuccess(String? msg) {
    _successMessage = msg;
    notifyListeners();
  }

  Future<bool> updateItem(
    UpdateItemRequest request, {
    File? itemImage,
    BuildContext? context,
  }) async {
    _setLoading(true);
    _setError(null);
    _setSuccess(null);

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _setError('Session expired. Please log in again.');
        _setLoading(false);
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      int? finalBranchId;
      if (context != null) {
        final selectedBranchProvider = Provider.of<SelectedBranchProvider>(
          context,
          listen: false,
        );
        if (selectedBranchProvider.hasSelectedBranch) {
          finalBranchId = int.tryParse(
            selectedBranchProvider.selectedBranchId ?? '',
          );
        }
      }

      final uri = Uri.parse("${BaseUrl.apiUrl}Item/UpdateItem");
      var requestMultipart = http.MultipartRequest('POST', uri);

      requestMultipart.headers['Authorization'] = 'Bearer $accessToken';
      requestMultipart.fields['ItemId'] = request.itemId;
      requestMultipart.fields['BranchId'] = finalBranchId.toString();
      requestMultipart.fields['Name'] = request.name;
      requestMultipart.fields['MeasurementId'] = request.measurementId
          .toString();
      requestMultipart.fields['PurchaseRate'] = request.purchaseRate.toString();
      requestMultipart.fields['ItemType'] = request.itemType;
      requestMultipart.fields['WithTax'] = request.withTax.toString();
      requestMultipart.fields['LowStockAlert'] = request.lowStockAlert
          .toString();
      requestMultipart.fields['Status'] = request.Status.toString();

      // IMPORTANT: Set DeleteImage field based on request
      requestMultipart.fields['DeleteImage'] = request.DeleteImage.toString();
      print('DeleteImage field value: ${request.DeleteImage}');

      if (request.hsnCode != null && request.hsnCode!.isNotEmpty) {
        requestMultipart.fields['HsnCode'] = request.hsnCode!;
      } else {
        requestMultipart.fields['HsnCode'] = '';
      }

      if (request.description != null && request.description!.isNotEmpty) {
        requestMultipart.fields['Description'] = request.description!;
      } else {
        requestMultipart.fields['Description'] = '';
      }

      if (request.gstPercentage != null) {
        requestMultipart.fields['Gstpercentage'] = request.gstPercentage
            .toString();
      }
      if (request.TaxId != null) {
        requestMultipart.fields['TaxId'] = request.TaxId.toString();
      }

      if (request.minimumStockLevel != null) {
        requestMultipart.fields['MinimumStockLevel'] = request.minimumStockLevel
            .toString();
      }

      if (request.openingStock != null) {
        requestMultipart.fields['OpeningStock'] = request.openingStock
            .toString();
      }

      if (request.asOfDate != null && request.asOfDate!.isNotEmpty) {
        requestMultipart.fields['AsOfDate'] = request.asOfDate!;
      }

      // Handle image based on DeleteImage flag
      if (request.DeleteImage == true) {
        // When DeleteImage is true, send empty string for ItemImage
        print('DeleteImage is TRUE - sending empty string for ItemImage');
        requestMultipart.fields['ItemImage'] = '';
      } else if (itemImage != null && await itemImage.exists()) {
        // When DeleteImage is false and we have a new image, send the new image
        print('DeleteImage is FALSE - sending new image file');
        final fileExtension = itemImage.path.split('.').last.toLowerCase();
        final mimeType = _getMimeType(fileExtension);

        final multipartFile = await http.MultipartFile.fromPath(
          'ItemImage',
          itemImage.path,
          contentType: MediaType.parse(mimeType),
          filename:
              'item_image_${DateTime.now().millisecondsSinceEpoch}.$fileExtension',
        );
        requestMultipart.files.add(multipartFile);
      } else {
        // When DeleteImage is false and no new image, don't send anything (keep existing image)
        print(
          'DeleteImage is FALSE - keeping existing image (no new image provided)',
        );
      }

      // Print detailed request information
      print("=================== IMAGE REQUEST DETAILS ===================");
      print("DeleteImage field: ${requestMultipart.fields['DeleteImage']}");
      print("Has new image file: ${itemImage != null}");
      print(
        "Image file exists: ${itemImage != null ? await itemImage.exists() : 'N/A'}",
      );
      print("Number of files to send: ${requestMultipart.files.length}");
      print("All fields being sent:");
      requestMultipart.fields.forEach((key, value) {
        print("  $key: $value");
      });

      if (requestMultipart.files.isNotEmpty) {
        print("Files being sent:");
        for (var file in requestMultipart.files) {
          print("  - Field: ${file.field}, Filename: ${file.filename}");
        }
      } else {
        print("No image files being sent");

        // Check if ItemImage field is explicitly set
        if (requestMultipart.fields.containsKey('ItemImage')) {
          print(
            "ItemImage field value: '${requestMultipart.fields['ItemImage']}'",
          );
        }
      }
      print("=============================================================");

      final streamedResponse = await requestMultipart.send();
      final response = await http.Response.fromStream(streamedResponse);

      // Print response for debugging
      print("=================== RESPONSE ===================");
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      print("================================================");

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;

      if (response.statusCode == 200) {
        if (body is Map<String, dynamic>) {
          final message = body['message']?.toString().toLowerCase() ?? '';
          if (message.contains('success') || message.contains('created')) {
            _setSuccess('Item updated successfully!');
            return true;
          } else {
            _setError(message.isNotEmpty ? message : 'Failed to update item');
            return false;
          }
        } else {
          _setSuccess('Item updated successfully!');
          return true;
        }
      } else {
        String errorMessage = 'Something went wrong. Please try again.';
        if (body is Map) {
          errorMessage =
              body['message'] ??
              body['error'] ??
              body['title'] ??
              ErrorUtils.extractErrorMessage(body);
        } else {
          errorMessage = ErrorUtils.extractErrorMessage(response);
        }
        _setError(errorMessage);
        return false;
      }
    } catch (e) {
      final errorMsg = ErrorUtils.extractErrorMessage(e);
      _setError(errorMsg);
      return false;
    } finally {
      _setLoading(false);
    }
  }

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
  }

  /// Reset messages
  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
