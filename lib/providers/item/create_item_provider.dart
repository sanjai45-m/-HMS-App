import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:provider/provider.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/item/create_item_model.dart';
import '../branch/selected_branch_provider.dart';
import '../login/refresh_token_provider.dart';

class CreateItemProvider with ChangeNotifier {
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

  Future<bool> createItem(
    CreateItemRequest request, {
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

      final uri = Uri.parse("${BaseUrl.apiUrl}Item/CreateItem");
      var requestMultipart = http.MultipartRequest('POST', uri);
      requestMultipart.headers['Authorization'] = 'Bearer $accessToken';
      requestMultipart.fields['BranchId'] = finalBranchId.toString();
      requestMultipart.fields['Name'] = request.name;
      requestMultipart.fields['MeasurementId'] = request.measurementId
          .toString();
      requestMultipart.fields['PurchaseRate'] = request.purchaseRate.toString();
      requestMultipart.fields['ItemType'] = request.itemType;
      requestMultipart.fields['WithTax'] = request.withTax.toString();
      requestMultipart.fields['LowStockAlert'] = request.lowStockAlert
          .toString();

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
      if (request.ItemCode != null) {
        requestMultipart.fields['ItemCode'] = request.ItemCode.toString();
      }

      if (request.openingStock != null) {
        requestMultipart.fields['OpeningStock'] = request.openingStock
            .toString();
      }

      if (request.asOfDate != null && request.asOfDate!.isNotEmpty) {
        requestMultipart.fields['AsOfDate'] = request.asOfDate!;
      }

      if (itemImage != null && await itemImage.exists()) {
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
      } else {}

      final streamedResponse = await requestMultipart.send();
      final response = await http.Response.fromStream(streamedResponse);

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (body is Map<String, dynamic>) {
          final message = body['message']?.toString().toLowerCase() ?? '';
          if (message.contains('success') || message.contains('created')) {
            _setSuccess('Item created successfully!');
            return true;
          } else {
            _setError(message.isNotEmpty ? message : 'Failed to create item');
            return false;
          }
        } else {
          _setSuccess('Item created successfully!');
          return true;
        }
      } else {
        _errorMessage = body['message'] ?? "Failed to Create Item.";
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

  void resetMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
