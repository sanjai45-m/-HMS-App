import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/housekeeping/housekeeping_model.dart';
import '../login/refresh_token_provider.dart';

class HousekeepingProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  HousekeepingResponse? _housekeepingData;
  List<HousekeepingData> _filteredData = [];
  String _currentSearchQuery = '';
  String _currentFilterStatus = 'all';
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  HousekeepingResponse? get housekeepingData => _housekeepingData;
  List<HousekeepingData> get filteredData => _filteredData;

  Future<bool> fetchHousekeepingDetails({int? roomId}) async {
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
      notifyListeners();

      final url = Uri.parse("${BaseUrl.apiUrl}Room/GetAllHouseKeepingAndMaintance${roomId != null ?
      '?RoomId=$roomId' : ''}",);

      final response = await http.get(url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
      );

      final body = json.decode(response.body);

      if (response.statusCode == 200) {
        _housekeepingData = HousekeepingResponse.fromJson(body);
        _applyFilters();
        notifyListeners();
        return true;
      } else {
        _errorMessage = body['message'] ?? "Failed to fetch housekeeping details.";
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

  void _applyFilters() {
    if (_housekeepingData == null) {
      _filteredData = [];
      return;
    }

    List<HousekeepingData> tempData = _housekeepingData!.data;

    if (_currentFilterStatus.toLowerCase() != 'all') {
      tempData = tempData.where((item) => item.cleaningStatus.toLowerCase() == _currentFilterStatus.toLowerCase(),).toList();
    }

    if (_currentSearchQuery.isNotEmpty) {
      tempData = tempData.where((item) =>
                item.roomNumber.toLowerCase().contains(_currentSearchQuery.toLowerCase(),) ||
                item.specialInstructions.toLowerCase().contains(_currentSearchQuery.toLowerCase(),) ||
                item.reportedBy.toLowerCase().contains(_currentSearchQuery.toLowerCase(),),).toList();
    }
    _filteredData = tempData;
  }

  void filterByStatus(String status) {
    _currentFilterStatus = status;
    _applyFilters();
    notifyListeners();
  }

  void searchData(String query) {
    _currentSearchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  List<HousekeepingData> getFilteredDataForTab(int tabIndex) {
    final List<HousekeepingData> allData = _housekeepingData?.data ?? [];

    List<HousekeepingData> tabFilteredData;
    switch (tabIndex) {
      case 0:
        tabFilteredData = allData.where((item) => _normalizeStatus(item.cleaningStatus) == 'maintenance',).toList();
        break;
      case 1:
        tabFilteredData = allData.where((item) => _normalizeStatus(item.cleaningStatus) == 'dirty').toList();
        break;
      case 2:
        tabFilteredData = allData.where((item) => _normalizeStatus(item.cleaningStatus).contains('clean'),).toList();
        break;
      default:
        tabFilteredData = [];
    }

    if (_currentSearchQuery.isNotEmpty) {
      return tabFilteredData.where(
            (item) => item.roomNumber?.toLowerCase().contains(_currentSearchQuery.toLowerCase(),) == true ||
                item.specialInstructions?.toLowerCase().contains(_currentSearchQuery.toLowerCase(),) == true ||
                item.reportedBy?.toLowerCase().contains(_currentSearchQuery.toLowerCase(),) == true,).toList();
    }

    return tabFilteredData;
  }

  String _normalizeStatus(String status) {
    return status.trim().toLowerCase();
  }

  List<HousekeepingData> getAllDataForTab(int tabIndex) {
    if (_housekeepingData == null) return [];

    switch (tabIndex) {
      case 0:
        return _housekeepingData!.data.where((item) => _normalizeStatus(item.cleaningStatus) == 'maintenance',).toList();
      case 1:
        return _housekeepingData!.data.where((item) => _normalizeStatus(item.cleaningStatus) == 'dirty').toList();
      case 2:
        return _housekeepingData!.data.where((item) => _normalizeStatus(item.cleaningStatus).contains('clean'),).toList();
      default:
        return [];
    }
  }

  void clearData() {
    _housekeepingData = null;
    _filteredData = [];
    _currentSearchQuery = '';
    _currentFilterStatus = 'all';
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSearch() {
    _currentSearchQuery = '';
    _applyFilters();
    notifyListeners();
  }
}
