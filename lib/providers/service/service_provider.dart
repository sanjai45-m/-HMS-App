import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/service/service_model.dart';
import '../../models/service/service_request_model.dart';
import '../login/refresh_token_provider.dart';

class ServiceProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  List<ServiceModel> _services = [];
  List<ServiceModel> _filteredServices = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ServiceModel> get services => _services;
  List<ServiceModel> get filteredServices => _filteredServices;

  void resetMessages() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> getAllServices() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final Uri url = Uri.parse("${BaseUrl.apiUrl}Service/GetAllServices");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          "Authorization": "Bearer $accessToken",
        },
      );

      debugPrint('Status code: ${response.statusCode}');
      debugPrint('Raw response: ${response.body}');

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final serviceResponse = ServiceResponse.fromJson(body);

        _services = serviceResponse.services;
        _filteredServices = _services;

        debugPrint('Fetched ${_services.length} services');
        debugPrint(
          'Sample service tax: ${_services.first.tax.length} tax items',
        );
        return true;
      } else {
        _errorMessage =
            'Failed to fetch services. Status code: ${response.statusCode}';
        debugPrint('Backend returned error: $_errorMessage');
        return false;
      }
    } catch (e) {
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      debugPrint('Exception in getAllServices: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filter services by category
  void filterServicesByCategory(int? categoryId) {
    if (categoryId == null) {
      _filteredServices = _services;
    } else {
      _filteredServices = _services
          .where((service) => service.serviceCategoryId == categoryId)
          .toList();
    }
    notifyListeners();
  }

  // Filter services by search query
  void filterServicesByQuery(String query) {
    if (query.isEmpty) {
      _filteredServices = _services;
    } else {
      _filteredServices = _services
          .where(
            (service) =>
                service.serviceName.toLowerCase().contains(
                  query.toLowerCase(),
                ) ||
                service.description.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  // Get unique categories
  List<Map<String, dynamic>> getServiceCategories() {
    final categoryMap = <int, Map<String, dynamic>>{};

    for (var service in _services) {
      if (!categoryMap.containsKey(service.serviceCategoryId)) {
        categoryMap[service.serviceCategoryId] = {
          'categoryId': service.serviceCategoryId,
          'categoryName': service.serviceCategoryName,
        };
      }
    }

    return categoryMap.values.toList();
  }

  // Get service by ID
  ServiceModel? getServiceById(int serviceId) {
    try {
      return _services.firstWhere((service) => service.serviceId == serviceId);
    } catch (e) {
      return null;
    }
  }

  // Get services with tax
  List<ServiceModel> getServicesWithTax() {
    return _services.where((service) => service.tax.isNotEmpty).toList();
  }

  // Get services without tax
  List<ServiceModel> getServicesWithoutTax() {
    return _services.where((service) => service.tax.isEmpty).toList();
  }

  // Get services by tax name
  List<ServiceModel> getServicesByTaxName(String taxName) {
    return _services
        .where(
          (service) => service.tax.any(
            (tax) => tax.taxName.toLowerCase().contains(taxName.toLowerCase()),
          ),
        )
        .toList();
  }
}

class GetAllServiceProvider with ChangeNotifier {
  List<ServiceModel> _serviceList = [];
  ServicePagination? _pagination;

  int _page = 1;
  bool _isLoading = false;

  String? _orderBy;
  String? _order;
  String? _errorMessage;

  List<ServiceModel> get serviceList => _serviceList;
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
    _serviceList.clear();
    _pagination = null;
    _page = 1;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> fetchServiceList({
    bool loadMore = false,
    bool? status,
    bool? getAll,
    bool? isFreeService,
    String? search,
    int? serviceCategoryId,
    String? fromDate,
    String? toDate,
  }) async {
    debugPrint("Step 1: Starting fetchServiceList. loadMore: $loadMore");
    if (_isLoading) return false;

    if (!loadMore) {
      debugPrint("Step 2: Not loading more, resetting list and page.");
      _serviceList.clear();
      _page = 1;
      _pagination = null;
    }

    debugPrint("Step 3: Setting isLoading to true and notifying listeners.");
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      debugPrint("Step 4: Ensuring auth token is valid.");
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();
      if (!isTokenValid) {
        debugPrint("Step 4.1: Token is invalid or expired.");
        _errorMessage = "Invalid or expired token.";
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      debugPrint("Step 5: Creating request model for page $_page.");
      final request = ServiceRequestModel(
        page: _page,
        limit: 10,
        filter: ServiceFilter(
          status,
          getAll,
          isFreeService,
          search,
          serviceCategoryId,
          _orderBy,
          _order,
          fromDate,
          toDate,
        ),
      );

      debugPrint("Step 6: Preparing API call to Service/GetAllServices.");
      final url = Uri.parse(
        "${BaseUrl.apiUrl}Service/GetAllServicesByPagination",
      );

      debugPrint("Step 7: Sending POST request.");
      debugPrint("Request Body: ${json.encode(request.toJson())}");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $accessToken",
          "Content-Type": "application/json",
        },
        body: json.encode(request.toJson()),
      );

      debugPrint(
        "Step 8: Received response with status code ${response.statusCode}.",
      );
      debugPrint("Response Body: ${response.body}");
      final responseBody = json.decode(response.body);
      debugPrint("🔹 Fetching Service Page $_page");

      if (response.statusCode == 200) {
        debugPrint("Step 9: Response is 200 OK. Parsing data.");
        final data = responseBody['data'];
        final serviceResponse = ServiceResponse.fromJson(data);

        _pagination = serviceResponse.pagination;
        debugPrint(
          "Step 10: Adding ${serviceResponse.services.length} new services to the list.",
        );
        _serviceList.addAll(serviceResponse.services);
        _page++;

        debugPrint(
          "✅ Received ${serviceResponse.services.length} new services",
        );
        debugPrint("🔹 Total after fetch: ${_serviceList.length}");
        debugPrint("Step 11: Notifying listeners and returning true.");

        notifyListeners();
        return true;
      } else {
        _errorMessage = responseBody['message'] ?? "Failed to fetch services.";
        notifyListeners();
        debugPrint(
          "Step 9.1: Response failed with status code ${response.statusCode}. Error: $_errorMessage",
        );
        return false;
      }
    } catch (e) {
      debugPrint("Step X: An exception occurred: $e");
      _errorMessage = ErrorUtils.extractErrorMessage(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      debugPrint(
        "Step 12: (Finally block) Setting isLoading to false and notifying listeners.",
      );
      notifyListeners();
    }
  }
}
