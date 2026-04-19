import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hms_backoffice/models/organization_model/main_organization_response_model.dart';
import 'package:hms_backoffice/models/organization_model/organization_filter_model.dart';
import 'package:hms_backoffice/models/organization_model/organization_response_model.dart';
import 'package:hms_backoffice/models/organization_model/total_records_model.dart';
import 'package:http/http.dart' as http;
import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../login/refresh_token_provider.dart';

class OrganizationListProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  List<OrganizationResponse> _organizations = [];
  TotalRecords? _totalRecords;
  int _currentPage = 1;
  int _limit = 10;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  List<OrganizationResponse> get organizations => _organizations;
  TotalRecords? get totalRecords => _totalRecords;
  int get totalCount => _totalRecords?.total ?? 0;
  int get currentPage => _currentPage;
  bool get hasNextPage => _totalRecords?.hasNextPage ?? false;
  bool get hasPreviousPage => _totalRecords?.hasPreviousPage ?? false;

  Future<void> fetchOrganizations({
    OrganizationFilter? filter,
    bool refresh = false,
    int? page,
  }) async {
    try {
      if (refresh) {
        _currentPage = 1;
        _organizations.clear();
        _totalRecords = null;
      }

      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      if (refresh || page == 1) {
        _isLoading = true;
      } else {
        _isLoadingMore = true;
      }
      _errorMessage = null;
      notifyListeners();

      final requestBody = {
        'organizationFilter': filter?.toJson() ?? {},
        'paginationRequest': {'page': page ?? _currentPage, 'limit': _limit},
      };

      final response = await http.post(
        Uri.parse(
          "${BaseUrl.apiUrl}Organization/GetAllOrganizationsWithPaggination",
        ),
        headers: {
          'Content-Type': 'application/json',
          if (accessToken != null) 'Authorization': 'Bearer $accessToken',
        },
        body: json.encode(requestBody),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        final organizationListResponse = MainOrganizationListResponse.fromJson(
          responseBody,
        );

        if (refresh || page == 1) {
          _organizations = organizationListResponse.organizations;
        } else {
          _organizations.addAll(organizationListResponse.organizations);
        }

        _totalRecords = organizationListResponse.totalRecords;
        _currentPage = page ?? (_currentPage + 1);

        notifyListeners();
      } else if (response.statusCode == 401) {
        _errorMessage = 'Unauthorized. Please log in again.';
        notifyListeners();
      } else if (response.statusCode == 400) {
        final error = responseBody['errors'] ?? responseBody['message'];
        _errorMessage = error?.toString() ?? 'Invalid request';
        notifyListeners();
      } else {
        _errorMessage =
            responseBody['message'] ??
            responseBody['error'] ??
            'Failed to load organizations';
        notifyListeners();
      }
    } catch (e) {
      print("Fetch Organizations Exception: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreOrganizations({OrganizationFilter? filter}) async {
    if (!_isLoadingMore && hasNextPage) {
      await fetchOrganizations(filter: filter, page: _currentPage + 1);
    }
  }

  Future<void> refreshOrganizations({OrganizationFilter? filter}) async {
    await fetchOrganizations(filter: filter, refresh: true);
  }

  Future<void> updateFilterAndRefresh(OrganizationFilter filter) async {
    await fetchOrganizations(filter: filter, refresh: true);
  }

  Future<void> applyFilterFromMap(Map<String, dynamic> filterMap) async {
    final filter = OrganizationFilter.fromJson(filterMap);
    await updateFilterAndRefresh(filter);
  }

  void reset() {
    _organizations.clear();
    _totalRecords = null;
    _currentPage = 1;
    _errorMessage = null;
    notifyListeners();
  }
}
