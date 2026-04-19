
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hms_backoffice/models/web_config/get_web_config_model.dart';
import 'package:http/http.dart'as http;
import '../../core/utils/constant.dart';

class GetWebConfigProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  WebConfiguration? _webConfiguration;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  WebConfiguration? get webConfiguration => _webConfiguration;


  Future<void> fetchWebConfig() async {
    try {
      final storage = const FlutterSecureStorage();
      final storedOrgId = await storage.read(key: 'organizationId');
      final orgId = int.tryParse(storedOrgId ?? '1') ?? 1;

      final url = Uri.parse(
        '${BaseUrl.apiUrl}WebConfig/GetWebConfig?orgId=$orgId',
      );

      _isLoading = true;
      notifyListeners();

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _webConfiguration = WebConfiguration.fromJson(data);
      } else {
        _errorMessage = 'Failed to fetch web config';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}