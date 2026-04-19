import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/web_config/web_config_model.dart';
import '../login/refresh_token_provider.dart';

class WebConfigProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  WebConfigModel? _currentConfig;
  List<CancellationRuleModel> _cancellationRules = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  WebConfigModel? get currentConfig => _currentConfig;
  List<CancellationRuleModel> get cancellationRules => _cancellationRules;

  // Method to update configuration data
  void updateConfigData({
    required WebConfigModel config,
    required List<CancellationRuleModel> rules,
  }) {
    _currentConfig = config;
    _cancellationRules = rules;
  }

  Future<bool> saveWebConfig() async {
    try {
      if (_currentConfig == null) {
        _errorMessage = 'Configuration data is not set';
        notifyListeners();
        return false;
      }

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

      final mainConfigResult = await _updateWebConfig(
        _currentConfig!,
        accessToken,
      );

      if (!mainConfigResult) {
        return false;
      }

      _successMessage = "Web configuration saved successfully.";
      notifyListeners();
      return true;
    } catch (e) {
      print("Exception during saveWebConfig: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _updateWebConfig(
    WebConfigModel config,
    String? accessToken,
  ) async {
    try {
      final uri = Uri.parse('${BaseUrl.apiUrl}WebConfig/UpdateWebConfig');
      final request = http.MultipartRequest("POST", uri);

      if (accessToken != null) {
        request.headers["Authorization"] = "Bearer $accessToken";
      }

      // Add form fields
      request.fields['ConfigurationId'] = (config.configurationId ?? 0)
          .toString();
      request.fields['OrganizationId'] = config.organizationId.toString();
      request.fields['InvoiceHeading'] = config.invoiceHeading;
      request.fields['InvoiceName'] = config.invoiceName;
      request.fields['GSTIN'] = config.gstin;
      request.fields['CheckInTime'] = config.checkInTime;
      request.fields['CheckOutTime'] = config.checkOutTime;
      request.fields['MaximumReservation'] = config.maximumReservation
          .toString();
      request.fields['InvoiceAddress'] = config.invoiceAddress;
      request.fields['SpecialInstructions'] = config.specialInstructions ?? '';
      request.fields['PropertyRules'] = config.propertyRules ?? '';
      request.fields['CancellationPolicy'] = config.cancellationPolicy ?? '';
      request.fields['MobileNo'] = config.mobileNo ?? '';
      request.fields['Email'] = config.email ?? '';
      request.fields['FaceBook'] = config.facebook ?? '';
      request.fields['Instagram'] = config.instagram ?? '';
      request.fields['Twitter'] = config.twitter ?? '';
      request.fields['GoogleMapUrl'] = config.googleMapUrl ?? '';
      request.fields['TaxSplitUp'] = config.taxSplitUp.toString();
      request.fields['AverageRate'] = config.averageRate.toString();
      request.fields['MaximumRate'] = config.maximumRate.toString();
      request.fields['MinimumRate'] = config.minimumRate.toString();
      request.fields['OpenForBooking'] = config.openForBooking.toString();

      final rulesString = _buildCancellationPolicyRules();
      request.fields['CancellationPolicyRules'] = rulesString;

      if (config.InvoiceLogo != null && config.InvoiceLogo!.existsSync()) {
        final mimeType = lookupMimeType(config.InvoiceLogo!.path);
        final contentType = mimeType != null
            ? MediaType.parse(mimeType)
            : MediaType('image', 'png');
        request.files.add(
          await http.MultipartFile.fromPath(
            "InvoiceLogo",
            config.InvoiceLogo!.path,
            contentType: contentType,
            filename: 'logo.png',
          ),
        );
      }

      // Add signature image if exists
      if (config.signatureImage != null &&
          config.signatureImage!.existsSync()) {
        final mimeType = lookupMimeType(config.signatureImage!.path);
        final contentType = mimeType != null
            ? MediaType.parse(mimeType)
            : MediaType('image', 'png');
        request.files.add(
          await http.MultipartFile.fromPath(
            "SignatureImage",
            config.signatureImage!.path,
            contentType: contentType,
            filename: 'signature.png',
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("Response status: ${response.statusCode}");
      print("Response body: ${response.body}");

      Map<String, dynamic>? body;
      if (response.body.isNotEmpty) {
        try {
          body = json.decode(response.body) as Map<String, dynamic>?;
        } catch (e) {
          body = null;
          print("Failed to parse response body: $e");
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        _errorMessage = (body?['message'] is String)
            ? body!['message']
            : "Failed to update configuration. Status: ${response.statusCode}";
        return false;
      }
    } catch (e) {
      print("Exception during _updateWebConfig: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      return false;
    }
  }

  String _buildCancellationPolicyRules() {
    if (_cancellationRules.isEmpty) return '';

    // Convert to JSON array string
    final rulesJson = json.encode(
      _cancellationRules.map((rule) => rule.toJson()).toList(),
    );

    return rulesJson;
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
