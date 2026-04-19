import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/travel_agent/create_agent_request.dart';
import '../../models/travel_agent/create_agent_response.dart';
import '../login/refresh_token_provider.dart';

class CreateTAgentProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  TAgentData? _createdAgent;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  TAgentData? get createdAgent => _createdAgent;

  Future<bool> createTAgent({
    required String agentName,
    required String agentType,
    required String contactPersonName,
    required int contactNumber,
    required int alternateNumber,
    required String address,
    required String commissionType,
    required int commissionValue,
    required String commissionAppliedOn,
    required String billingCycle,
    required String settlementType,
    required int creditLimit,
    required String paymentTerms,
  })
  async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        _createdAgent = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      _createdAgent = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}TAgent/CreateTAgent");

      final request = CreateTAgentRequest(
        agentName: agentName,
        agentType: agentType,
        contactPersonName: contactPersonName,
        contactNumber: contactNumber,
        alternateNumber: alternateNumber,
        address: address,
        commissionType: commissionType,
        commissionValue: commissionValue,
        commissionAppliedOn: commissionAppliedOn,
        billingCycle: billingCycle,
        settlementType: settlementType,
        creditLimit: creditLimit,
        paymentTerms: paymentTerms,
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final createResponse = CreateTAgentResponse.fromJson(body);
        _successMessage = createResponse.message;
        _createdAgent = createResponse.data;
        _errorMessage = null;
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to create agent.";
        _successMessage = null;
        _createdAgent = null;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      _createdAgent = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTAgent({
    required int id,
    required String agentName,
    required String agentType,
    required String contactPersonName,
    required int contactNumber,
    required int alternateNumber,
    required String address,
    required String commissionType,
    required int commissionValue,
    required String commissionAppliedOn,
    required String billingCycle,
    required String settlementType,
    required int creditLimit,
    required String paymentTerms,
    required bool status,
  })
  async {
    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _successMessage = null;
        _createdAgent = null;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      _isLoading = true;
      _errorMessage = null;
      _successMessage = null;
      _createdAgent = null;
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}TAgent/UpdateTAgent?id=$id");

      final request = UpdateTAgentRequest(
        agentName: agentName,
        agentType: agentType,
        contactPersonName: contactPersonName,
        contactNumber: contactNumber,
        alternateNumber: alternateNumber,
        address: address,
        commissionType: commissionType,
        commissionValue: commissionValue,
        commissionAppliedOn: commissionAppliedOn,
        billingCycle: billingCycle,
        settlementType: settlementType,
        creditLimit: creditLimit,
        paymentTerms: paymentTerms, status: status,
      );

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: json.encode(request.toJson()),
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        final createResponse = CreateTAgentResponse.fromJson(body);
        _successMessage = createResponse.message;
        _createdAgent = createResponse.data;
        _errorMessage = null;
        return true;
      } else {
        print('${response.statusCode}');
        _errorMessage = body['message'] ?? "Failed to create agent.";
        _successMessage = null;
        _createdAgent = null;
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _successMessage = null;
      _createdAgent = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = null;
    notifyListeners();
  }

  void clearAgentData() {
    _createdAgent = null;
    notifyListeners();
  }
}
