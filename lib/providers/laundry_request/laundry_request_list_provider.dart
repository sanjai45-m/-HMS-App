import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/constant.dart';
import '../../core/utils/error_utils.dart';
import '../../models/laundry_request/laundry_request_list_model.dart';
import '../../views/laundry_request/laundry_request_model.dart';
import '../login/refresh_token_provider.dart';

class LaundryRequestListProvider with ChangeNotifier {
  List<LaundryRequestData> _laundryRequests = [];
  ResponsePagination? _pagination;

  int _page = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _searchQuery;
  int? _selectedRoomId;
  String? _selectedStatus;
  String? _orderBy;
  String? _order;

  // Public getters
  List<LaundryRequestData> get laundryRequests => _laundryRequests;

  ResponsePagination? get pagination => _pagination;

  bool get isLoading => _isLoading;

  bool get isLoadingMore => _isLoadingMore;

  String? get errorMessage => _errorMessage;

  String? get searchQuery => _searchQuery;

  int? get selectedRoomId => _selectedRoomId;

  String? get selectedStatus => _selectedStatus;

  String? get orderBy => _orderBy;

  String? get order => _order;

  bool get hasMore => _pagination != null && _page <= _pagination!.totalPages;

  void setSearchQuery(String query) {
    _searchQuery = query.isNotEmpty ? query.trim() : null;
    _page = 1;
  }

  void setRoomFilter(int? roomId) {
    _selectedRoomId = roomId;
    _page = 1;
  }

  void setStatusFilter(String? status) {
    print('The status is $status');
    _selectedStatus = status;

    _page = 1;
  }

  void setSorting({String? orderBy, String? order}) {
    _orderBy = orderBy;
    _order = order;
    _page = 1;
  }

  void resetFilters() {
    _searchQuery = null;
    _selectedRoomId = null;
    _selectedStatus = null;
    _orderBy = null;
    _order = null;
    _page = 1;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void reset() {
    _laundryRequests.clear();
    _pagination = null;
    _page = 1;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> fetchLaundryRequests({bool loadMore = false}) async {
    if (_isLoading || (loadMore && _isLoadingMore)) return false;

    if (!loadMore) {
      _laundryRequests.clear();
      _page = 1;
      _pagination = null;
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }

    _errorMessage = null;
    notifyListeners();

    try {
      final tokenService = TokenService();
      final isTokenValid = await tokenService.ensureValidAccessToken();

      if (!isTokenValid) {
        _errorMessage = 'Session expired. Please log in again.';
        _isLoading = false;
        _isLoadingMore = false;
        notifyListeners();
        return false;
      }

      final accessToken = await tokenService.storage.read(key: 'access_token');

      final url = Uri.parse(
        "${BaseUrl.apiUrl}LaundryRequest/GetAllLaundryRequests",
      );

      final filter = LaundryRequestFilter(
        roomId: _selectedRoomId,
        order: _order,
        orderBy: _orderBy,
        search: _searchQuery,
        status: null,
        isCompleted: _selectedStatus == "By Status"
            ? null
            : (_selectedStatus == "Posted to Bill" ||
            _selectedStatus == "Delivered"
            ? true
            : false),
        isDelivered: _selectedStatus == "By Status"
            ? null
            : (_selectedStatus == "Delivered" ? true : false),
        getAll: _selectedStatus == "By Status"
            ? true
            : (_searchQuery != null ||
            _selectedRoomId != null ||
            _selectedStatus != null),
      );

      print('Laundry Request Filter Json is ${filter.toJson()}');
      final request = LaundryRequestListRequest(
        pagination: Pagination(page: _page, limit: 10),
        filter: filter,
      );

      final requestJson = request.toJson();
      final requestBody = json.encode(requestJson);

      try {
        final encoder = JsonEncoder.withIndent('  ');
        log(encoder.convert(requestJson));
      } catch (e) {
        log(requestBody);
      }

      final stopwatch = Stopwatch()..start();

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $accessToken",
        },
        body: requestBody,
      );

      stopwatch.stop();
      log(
        '📥 [Laundry List Provider] Response received in ${stopwatch.elapsedMilliseconds}ms',
      );
      log('📊 [Laundry List Provider] Response Status: ${response.statusCode}');

      final responseBody = response.body;
      log('📄 [Laundry List Provider] Response Body:');
      log('=' * 50);
      log(responseBody);
      log('=' * 50);

      if (response.statusCode == 200) {
        final body = json.decode(responseBody);
        final laundryResponse = LaundryRequestListResponse.fromJson(body);

        log('✅ [Laundry List Provider] Successfully parsed response');
        log('   - Message: ${laundryResponse.message}');
        log('   - Data count: ${laundryResponse.data.length}');
        log('   - Pagination: ${laundryResponse.pagination.total} total items');

        _pagination = laundryResponse.pagination;

        if (loadMore) {
          _laundryRequests.addAll(laundryResponse.data);
        } else {
          _laundryRequests = laundryResponse.data;
        }

        _page++;

        log('✨ [Laundry List Provider] Request completed successfully!');
        log('   - Total requests: ${_laundryRequests.length}');
        log('   - Next page: $_page');
        log('   - Has more: $hasMore');

        _isLoading = false;
        _isLoadingMore = false;
        notifyListeners();
        return true;
      } else {
        final body = json.decode(responseBody);
        final errorMsg = body['message'] ?? "Failed to fetch laundry requests.";

        log(
          '❌ [Laundry List Provider] HTTP Error ${response.statusCode}: $errorMsg',
        );

        _errorMessage = errorMsg;
        _isLoading = false;
        _isLoadingMore = false;
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      log('🔥 [Laundry List Provider] Exception occurred!');
      log('   Exception: $e');
      log('   Stack Trace: $stackTrace');

      _errorMessage = ErrorUtils.extractErrorMessage(e);
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
      return false;
    }
  }

  Map<String, List<LaundryRequestModel>> getGroupedRequests() {
    final Map<String, List<LaundryRequestModel>> grouped = {};

    for (final request in _laundryRequests) {
      final date = request.updatedDate != null ? request.updatedDate:request.createdDate;
      final dateKey =
          "${date.day.toString().padLeft(2, '0')} "
          "${_getMonthName(date.month)} "
          "${date.year} "
         ;

      // Format display date with time
      final formattedRequestDate =
          "${date.day.toString().padLeft(2, '0')}-"
          "${date.month.toString().padLeft(2, '0')}-"
          "${date.year} "
          ;

      // Format expected delivery date with time
      final expectedDate = request.expectedDeliveryDate;
      final formattedExpectedDate =
          "${expectedDate.day.toString().padLeft(2, '0')}-"
          "${expectedDate.month.toString().padLeft(2, '0')}-"
          "${expectedDate.year} "
          ;

      final uiRequest = LaundryRequestModel(
        requestNo: request.requestNo,
        roomNo: request.roomNo,
        guestName: request.guestName != null ? request.guestName! : 'Guest',
        guestMobile: request.contactNo.toString() ?? "",
        createdBy: "System",
        remarks: request.remarks ?? "",
        requestDate: formattedRequestDate,
        rawRequestDate: request.date,
        expectedDelivery: formattedExpectedDate,
        rawExpectedDeliveryDate: request.expectedDeliveryDate,
        billingStatus: request.isCompleted ? 'Posted to Bill' : 'Pending',
        deliveryStatus: request.isDelivered ? 'Delivered' : 'Pending',
        bookingRoomMapId: request.bookingRoomMapId,
        laundryRequestId: request.laundryRequestId,
        contactNo: request.contactNo != null ? request.contactNo! : 0,
        items: request.laundryProducts.map((product) {
          return LaundryItemModel(
            laundryRequestProductId: product.laundryRequestProductId,
            name: product.productName,
            rate: product.basePrice,
            imageAsset: product.productImage,
            serviceType: product.serviceName,
            quantity: product.quantity,
            productId: product.productId,
            serviceId: product.serviceId,
          );
        }).toList(),
        isCompleted: request.isCompleted,
        roomId: request.roomId,
        isDelivered: request.isDelivered,
      );

      grouped.putIfAbsent(dateKey, () => []).add(uiRequest);
    }

    return grouped;
  }

  String _getMonthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }
}
