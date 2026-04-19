// providers/package/package_provider.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/packages/package_model.dart';
import '../../models/packages/packages_request_model.dart';
import '../login/refresh_token_provider.dart';

class PackageProvider with ChangeNotifier {
  List<PackageModel> _packages = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PackageModel> get packages => _packages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> fetchAllPackages({
    String baseUrl = BaseUrl.apiUrl,
    int? branchId,
  }) async {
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

    try {
      String url = '${baseUrl}TouristPackage/GetAllPackages';

      // Add branch filter if provided
      if (branchId != null) {
        url += '?branchId=$branchId';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
      );

      _isLoading = false;

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          _errorMessage = 'Empty response from server';
          notifyListeners();
          return false;
        }

        try {
          print('Response body: ${response.body}');
          final Map<String, dynamic> responseData = json.decode(response.body);
          final List<dynamic> packagesList = responseData['packages'] ?? [];

          _packages = packagesList.map((packageJson) {
            return PackageModel.fromJson(packageJson as Map<String, dynamic>);
          }).toList();

          print('✅ Successfully loaded ${_packages.length} packages');
          notifyListeners();
          return true;
        } catch (parseError) {
          _errorMessage = 'Failed to parse package data: $parseError';
          print('❌ JSON parsing error: $parseError');
          print('❌ Response body: ${response.body}');
          notifyListeners();
          return false;
        }
      } else {
        _errorMessage =
            'Failed to load packages: ${response.statusCode} - ${response.reasonPhrase}';
        print('❌ HTTP Error: $_errorMessage');
        print('❌ Response body: ${response.body}');
        notifyListeners();
        return false;
      }
    } catch (error) {
      _isLoading = false;
      _errorMessage = 'Network error: $error';
      print('❌ Network error: $error');
      notifyListeners();
      return false;
    }
  }

  // Filter packages by branch
  List<PackageModel> getPackagesByBranch(int branchId) {
    return _packages.where((pkg) => pkg.branchId == branchId).toList();
  }

  // Get package by ID
  PackageModel? getPackageById(int packageId) {
    try {
      return _packages.firstWhere((pkg) => pkg.packageId == packageId);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

class TouristPackageProvider with ChangeNotifier {
  List<PackageModel> _touristPackageList = [];
  PackagePagination? _pagination;

  int _page = 1;
  bool _isLoading = false;

  String? _orderBy;
  String? _order;
  String? _errorMessage;

  List<PackageModel> get touristPackageList => _touristPackageList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasMore =>
      _pagination != null && _page <= (_pagination?.totalPages ?? 0);

  void setSorting({required String orderBy, required String order}) {
    _orderBy = orderBy;
    _order = order;
    notifyListeners();
  }

  void reset() {
    _touristPackageList.clear();
    _pagination = null;
    _page = 1;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> fetchTouristPackageList({
    bool loadMore = false,
    bool? status,
    bool? getAll,
    bool? isFreeService,
    String? search,
    int? serviceCategoryId,
    String? fromDate,
    String? toDate,
  }) async {
    if (_isLoading) return false;

    if (!loadMore) {
      _touristPackageList.clear();
      _page = 1;
      _pagination = null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final request = PackagesRequestModel(
        page: _page,
        limit: 10,
        filter: PackagesFilter(
          status,
          getAll,
          search,
          serviceCategoryId,
          _orderBy,
          _order,
          fromDate,
          toDate,
        ),
      );

      final url = Uri.parse(
        "${BaseUrl.apiUrl}TouristPackage/GetAllPackagesByPagination",
      );

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      final responseBody = json.decode(response.body);
      debugPrint("🔹 Fetching Package Page $_page");

      if (response.statusCode == 200) {
        final data = responseBody['data'];
        final touristPackageResponse = PackageResponse.fromJson(data);

        _pagination = touristPackageResponse.pagination;
        _touristPackageList.addAll(touristPackageResponse.packages);
        _page++;

        debugPrint(
          "✅ Received ${touristPackageResponse.packages.length} new packages",
        );
        debugPrint("🔹 Total after fetch: ${_touristPackageList.length}");

        notifyListeners();
        return true;
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch Package.";
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
